import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/snackbars.dart';
import '../../../core/widgets/status_banner.dart';
import '../../periods/presentation/providers/period_providers.dart';
import '../data/ai_scan_settings.dart';
import '../data/schedule_image_picker.dart';
import '../domain/schedule_scan.dart';
import 'providers/scan_providers.dart';
import 'widgets/scanned_class_tile.dart';

/// Scan a timetable image with a user-provided AI endpoint and key, preview the
/// detected classes, and import them into the active period.
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  late final TextEditingController _endpointController;
  late final TextEditingController _modelController;
  late final TextEditingController _apiKeyController;
  bool _obscureKey = true;
  bool _busy = false;
  String? _error;
  String? _notice;
  PickedScheduleImage? _image;
  List<ScannedClass> _classes = const [];

  @override
  void initState() {
    super.initState();
    final settings = ref.read(aiScanSettingsProvider);
    _endpointController = TextEditingController(text: settings.endpoint);
    _modelController = TextEditingController(text: settings.model);
    _apiKeyController = TextEditingController(text: settings.apiKey);
  }

  @override
  void dispose() {
    _endpointController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveConfig({bool announce = false}) async {
    await ref
        .read(aiScanSettingsProvider.notifier)
        .saveConfig(
          endpoint: _endpointController.text,
          model: _modelController.text,
          apiKey: _apiKeyController.text,
        );
    if (announce && mounted) {
      showAppSnackBar(context, context.l10n.scanConfigSaved);
    }
  }

  String _messageFor(ScheduleScanException error) {
    final l10n = context.l10n;
    return switch (error.kind) {
      ScheduleScanErrorKind.missingApiKey => l10n.scanErrorMissingKey,
      ScheduleScanErrorKind.invalidEndpoint => l10n.scanErrorInvalidEndpoint,
      ScheduleScanErrorKind.insecureEndpoint => l10n.scanErrorInsecureEndpoint,
      ScheduleScanErrorKind.imageTooLarge => l10n.scanErrorImageTooLarge,
      ScheduleScanErrorKind.network => l10n.scanErrorNetwork,
      ScheduleScanErrorKind.unauthorized => l10n.scanErrorUnauthorized,
      ScheduleScanErrorKind.rateLimited => l10n.scanErrorRateLimited,
      ScheduleScanErrorKind.server => l10n.scanErrorServer,
      ScheduleScanErrorKind.invalidResponse => l10n.scanErrorInvalidResponse,
    };
  }

  Future<void> _pickImage() async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() {
      _error = null;
      _notice = null;
    });
    try {
      final picked = await ref.read(scheduleImagePickerProvider)();
      if (picked == null || !mounted) return;
      if (picked.bytes.isEmpty) {
        setState(() => _error = l10n.scanErrorEmptyImage);
        return;
      }
      if (picked.bytes.length > maxScheduleImageBytes) {
        setState(() => _error = l10n.scanErrorImageTooLarge);
        return;
      }
      setState(() {
        _image = picked;
        _classes = const [];
      });
    } on ScheduleScanException catch (error) {
      if (!mounted) return;
      setState(() => _error = _messageFor(error));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.scanErrorPicker);
    }
  }

  Future<void> _analyze() async {
    if (_busy) return;
    final l10n = context.l10n;
    final image = _image;
    if (image == null) {
      setState(() => _error = l10n.scanErrorNoImage);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    await _saveConfig();
    try {
      final result = await ref
          .read(scheduleScannerProvider)
          .scan(
            imageBytes: image.bytes,
            mimeType: image.mimeType,
            endpoint: ref.read(aiScanSettingsProvider).endpoint,
            model: ref.read(aiScanSettingsProvider).model,
            apiKey: ref.read(aiScanSettingsProvider).apiKey,
          );
      if (!mounted) return;
      setState(() {
        _busy = false;
        _classes = result;
        if (result.isEmpty) _notice = l10n.scanNoClasses;
      });
    } on ScheduleScanException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _messageFor(error);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.scanErrorInvalidResponse;
      });
    }
  }

  Future<void> _import() async {
    if (_busy || _classes.isEmpty) return;
    final l10n = context.l10n;
    final active = ref.read(activePeriodProvider).value;
    if (active == null) {
      setState(() => _error = l10n.scanErrorNoPeriod);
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
          .importClasses(periodId: active.id, classes: _classes);
      if (!mounted) return;
      final summary = l10n.scanImportSummary(
        result.imported,
        result.skipped,
        result.subjectsCreated,
      );
      setState(() {
        _busy = false;
        _classes = const [];
        _image = null;
        _notice = summary;
      });
      showAppSnackBar(context, summary);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.scanErrorImport;
      });
    }
  }

  void _removeClass(int index) {
    setState(() {
      _classes = [..._classes]..removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final active = ref.watch(activePeriodProvider).value;
    final image = _image;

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
                    title: l10n.scanTitle,
                    subtitle: l10n.scanSubtitle,
                    leading: BoardIconButton(
                      icon: AppIconsRegular.arrowLeft,
                      tooltip: l10n.backTooltip,
                      onPressed: () => context.go('/explore'),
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
                                l10n.scanPrivacyTitle,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.scanPrivacyBody,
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
                              icon: AppIconsRegular.slidersHorizontal,
                              size: 40,
                              radius: 11,
                              foreground: c.primaryBright,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                l10n.scanConfigSection,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          key: const Key('scan-endpoint-field'),
                          controller: _endpointController,
                          enabled: !_busy,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.scanEndpointLabel,
                            hintText: l10n.scanEndpointHint,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const Key('scan-model-field'),
                          controller: _modelController,
                          enabled: !_busy,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.scanModelLabel,
                            hintText: l10n.scanModelHint,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const Key('scan-api-key-field'),
                          controller: _apiKeyController,
                          enabled: !_busy,
                          obscureText: _obscureKey,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.scanApiKeyLabel,
                            hintText: l10n.scanApiKeyHint,
                            prefixIcon: Icon(
                              AppIconsRegular.lockOpen,
                              size: 18,
                              color: c.textMuted,
                            ),
                            suffixIcon: TextButton(
                              key: const Key('scan-key-visibility'),
                              onPressed: _busy
                                  ? null
                                  : () => setState(
                                      () => _obscureKey = !_obscureKey,
                                    ),
                              child: Text(
                                _obscureKey
                                    ? l10n.syncShowToken
                                    : l10n.syncHideToken,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const Key('scan-save-button'),
                          onPressed: _busy
                              ? null
                              : () => _saveConfig(announce: true),
                          icon: const Icon(AppIconsRegular.check, size: 16),
                          label: Text(l10n.scanSaveConfig),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  BoardCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconTile(
                              icon: AppIconsRegular.calendarStar,
                              size: 40,
                              radius: 11,
                              foreground: c.primaryBright,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                l10n.scanImageSection,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (image == null)
                          Text(
                            l10n.scanNoImageHint,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: c.textMuted,
                              height: 1.45,
                            ),
                          )
                        else ...[
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 220),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: c.inputFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: c.outline),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(
                                image.bytes,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Text(
                                        image.fileName,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(color: c.textMuted),
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                AppIconsRegular.note,
                                size: 15,
                                color: c.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  image.fileName,
                                  key: const Key('scan-file-name'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: c.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('scan-pick-button'),
                              onPressed: _busy ? null : _pickImage,
                              icon: const Icon(
                                AppIconsRegular.magnifyingGlass,
                                size: 16,
                              ),
                              label: Text(
                                image == null
                                    ? l10n.scanPickImage
                                    : l10n.scanChangeImage,
                              ),
                            ),
                            FilledButton.icon(
                              key: const Key('scan-analyze-button'),
                              onPressed: _busy || image == null
                                  ? null
                                  : _analyze,
                              icon: const Icon(
                                AppIconsRegular.arrowClockwise,
                                size: 17,
                              ),
                              label: Text(l10n.scanAnalyze),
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
                                l10n.scanWorking,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          StatusBanner(
                            key: const Key('scan-error'),
                            message: _error!,
                            icon: AppIconsRegular.warningCircle,
                            foreground: c.danger,
                            background: c.dangerSurface,
                            border: c.dangerBorder,
                          ),
                        ],
                        if (_notice != null) ...[
                          const SizedBox(height: 16),
                          StatusBanner(
                            key: const Key('scan-notice'),
                            message: _notice!,
                            icon: AppIconsRegular.checkCircle,
                            foreground: c.accent,
                            background: c.inputFill,
                            border: c.outline,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_classes.isNotEmpty) ...[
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
                                      l10n.scanPreviewSection(_classes.length),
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
                          const SizedBox(height: 14),
                          for (var i = 0; i < _classes.length; i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            ScannedClassTile(
                              key: Key('scan-class-$i'),
                              item: _classes[i],
                              onRemove: _busy ? null : () => _removeClass(i),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            key: const Key('scan-import-button'),
                            onPressed: _busy || active == null ? null : _import,
                            icon: const Icon(AppIconsRegular.plus, size: 17),
                            label: Text(l10n.scanImportButton(_classes.length)),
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
                                l10n.scanHelpTitle,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.scanHelpBody,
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
