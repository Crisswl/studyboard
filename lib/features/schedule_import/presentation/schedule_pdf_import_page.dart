import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/snackbars.dart';
import '../../../core/widgets/status_banner.dart';
import '../../ai_scan/presentation/providers/scan_providers.dart';
import '../../ai_scan/presentation/widgets/scanned_class_tile.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../data/pdf_schedule_extractor.dart';
import '../data/schedule_pdf_picker.dart';
import '../domain/pdf_schedule_parser.dart';
import 'providers/pdf_import_providers.dart';

/// Reads a timetable PDF locally, previews the detected classes (filtered by
/// section when the PDF lists several) and imports them into the active period.
class SchedulePdfImportPage extends ConsumerStatefulWidget {
  const SchedulePdfImportPage({super.key});

  @override
  ConsumerState<SchedulePdfImportPage> createState() =>
      _SchedulePdfImportPageState();
}

class _SchedulePdfImportPageState extends ConsumerState<SchedulePdfImportPage> {
  bool _busy = false;
  String? _error;
  String? _notice;
  PickedSchedulePdf? _file;
  ParsedSchedule? _parsed;
  String? _selectedSection;
  List<ParsedScheduleClass> _visible = const [];

  String _messageForPdfError(PdfScheduleError kind) {
    final l10n = context.l10n;
    return switch (kind) {
      PdfScheduleError.emptyFile => l10n.pdfImportErrorEmpty,
      PdfScheduleError.tooLarge => l10n.pdfImportErrorTooLarge,
      PdfScheduleError.notPdf => l10n.pdfImportErrorNotPdf,
      PdfScheduleError.tooManyPages => l10n.pdfImportErrorTooManyPages,
      PdfScheduleError.unreadable => l10n.pdfImportErrorUnreadable,
      PdfScheduleError.noText => l10n.pdfImportErrorNoText,
    };
  }

  List<ParsedScheduleClass> _filter(ParsedSchedule parsed, String? section) {
    if (section == null) return List.of(parsed.classes);
    return parsed.classes.where((item) => item.section == section).toList();
  }

  Future<void> _pickPdf() async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() {
      _error = null;
      _notice = null;
    });

    final PickedSchedulePdf? picked;
    try {
      picked = await ref.read(schedulePdfPickerProvider)();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.pdfImportErrorPicker);
      return;
    }
    if (picked == null || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _file = picked;
      _parsed = null;
      _selectedSection = null;
      _visible = const [];
    });

    try {
      final parsed = await ref
          .read(schedulePdfAnalyzerProvider)
          .analyze(picked.bytes);
      if (!mounted) return;
      final selected = parsed.sections.isNotEmpty
          ? parsed.sections.first
          : null;
      final visible = _filter(parsed, selected);
      setState(() {
        _busy = false;
        _parsed = parsed;
        _selectedSection = selected;
        _visible = visible;
        if (visible.isEmpty) _notice = l10n.pdfImportNoClasses;
      });
    } on PdfScheduleException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _messageForPdfError(error.kind);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.pdfImportErrorUnknown;
      });
    }
  }

  void _selectSection(String? section) {
    final parsed = _parsed;
    if (parsed == null) return;
    final visible = _filter(parsed, section);
    setState(() {
      _selectedSection = section;
      _visible = visible;
      _error = null;
      _notice = visible.isEmpty ? context.l10n.pdfImportNoClasses : null;
    });
  }

  void _removeClass(int index) {
    setState(() {
      _visible = [..._visible]..removeAt(index);
    });
  }

  Future<void> _import() async {
    if (_busy || _visible.isEmpty) return;
    final l10n = context.l10n;
    final active = ref.read(activePeriodProvider).value;
    if (active == null) {
      setState(() => _error = l10n.pdfImportErrorNoPeriod);
      showAppSnackBar(context, l10n.pdfImportErrorNoPeriod, isError: true);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await ref
          .read(scheduleImporterProvider)
          .importClasses(
            periodId: active.id,
            classes: [for (final item in _visible) item.draft],
          );
      if (!mounted) return;
      final summary = l10n.scanImportSummary(
        result.imported,
        result.skipped,
        result.subjectsCreated,
      );
      setState(() {
        _busy = false;
        _file = null;
        _parsed = null;
        _selectedSection = null;
        _visible = const [];
      });
      showAppSnackBar(context, summary);
      context.go('/schedule');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.pdfImportErrorImport;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final file = _file;
    final parsed = _parsed;
    final sections = parsed?.sections ?? const <String>[];

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 720 ? 32.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 28, horizontal, 112),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.pdfImportTitle,
                    subtitle: l10n.pdfImportSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/settings'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  BoardCard(
                    radius: 18,
                    padding: const EdgeInsets.all(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [c.blueBannerStart, c.blueBannerEnd],
                    ),
                    borderColor: c.primaryBright.withValues(alpha: 0.55),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTile(
                          icon: AppIconsRegular.shieldCheck,
                          size: 46,
                          radius: 13,
                          background: Colors.white.withValues(alpha: 0.16),
                          foreground: Colors.white,
                          borderColor: Colors.white.withValues(alpha: 0.24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.pdfImportPrivacyTitle,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.pdfImportPrivacyBody,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  BoardCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconTile(
                              icon: AppIconsRegular.note,
                              size: 40,
                              radius: 11,
                              foreground: c.primaryBright,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                l10n.pdfImportFileSection,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (file == null)
                          Text(
                            l10n.pdfImportNoFileHint,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                              height: 1.45,
                            ),
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: c.inputFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: c.outline),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  AppIconsRegular.note,
                                  size: 18,
                                  color: c.primaryBright,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    file.fileName,
                                    key: const Key('pdf-file-name'),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color: c.text,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('pdf-pick-button'),
                              onPressed: _busy ? null : _pickPdf,
                              icon: const Icon(
                                AppIconsRegular.magnifyingGlass,
                                size: 16,
                              ),
                              label: Text(
                                file == null
                                    ? l10n.pdfImportPick
                                    : l10n.pdfImportChange,
                              ),
                            ),
                          ],
                        ),
                        if (_busy) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n.pdfImportWorking,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          StatusBanner.error(
                            context,
                            key: const Key('pdf-error'),
                            message: _error!,
                            icon: AppIconsRegular.warningCircle,
                          ),
                        ],
                        if (_notice != null) ...[
                          const SizedBox(height: 16),
                          StatusBanner.notice(
                            context,
                            key: const Key('pdf-notice'),
                            message: _notice!,
                            icon: AppIconsRegular.checkCircle,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_visible.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    BoardCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconTile(
                                icon: AppIconsRegular.listChecks,
                                size: 40,
                                radius: 11,
                                foreground: c.primaryBright,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.pdfImportPreviewSection(
                                        _visible.length,
                                      ),
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      active == null
                                          ? l10n.scanNoPeriodHint
                                          : l10n.scanPreviewSubtitle(
                                              active.name,
                                            ),
                                      style: context.textTheme.bodySmall
                                          ?.copyWith(color: c.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (sections.length > 1) ...[
                            const SizedBox(height: 14),
                            Text(
                              l10n.pdfImportSectionLabel,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: c.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ChoicePill(
                                  key: const Key('pdf-section-all'),
                                  label: l10n.pdfImportAllSections,
                                  selected: _selectedSection == null,
                                  onTap: () => _selectSection(null),
                                ),
                                for (var s = 0; s < sections.length; s++)
                                  ChoicePill(
                                    key: Key('pdf-section-$s'),
                                    label: sections[s],
                                    selected: _selectedSection == sections[s],
                                    onTap: () => _selectSection(sections[s]),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 14),
                          for (var i = 0; i < _visible.length; i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            ScannedClassTile(
                              key: Key('pdf-class-$i'),
                              item: _visible[i].draft,
                              onRemove: _busy ? null : () => _removeClass(i),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            key: const Key('pdf-import-button'),
                            onPressed: _busy ? null : _import,
                            icon: const Icon(AppIconsRegular.plus, size: 17),
                            label: Text(
                              l10n.pdfImportImportButton(_visible.length),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  BoardCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIconsRegular.info,
                          size: 18,
                          color: c.primaryBright,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.pdfImportHelpTitle,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.pdfImportHelpBody,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: c.textMuted,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
