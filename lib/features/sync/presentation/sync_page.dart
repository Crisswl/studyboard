import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/build_context_x.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/board_card.dart';
import '../../../core/widgets/icon_tile.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/snackbars.dart';
import '../data/sync_remote.dart';
import '../data/sync_settings.dart';
import 'providers/sync_providers.dart';

/// Optional self-hosted sync: configure a server URL and token, probe it, and
/// run a two-way merge. Everything is inert until the user presses a button.
class SyncPage extends ConsumerStatefulWidget {
  const SyncPage({super.key});

  @override
  ConsumerState<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends ConsumerState<SyncPage> {
  late final TextEditingController _urlController;
  late final TextEditingController _tokenController;
  bool _obscureToken = true;
  bool _busy = false;
  String? _status;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(syncSettingsProvider);
    _urlController = TextEditingController(text: settings.serverUrl);
    _tokenController = TextEditingController(text: settings.token);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  String _errorMessage(SyncException error) {
    final l10n = context.l10n;
    return switch (error.kind) {
      SyncErrorKind.notConfigured => l10n.syncErrorNotConfigured,
      SyncErrorKind.insecureUrl => l10n.syncErrorInsecure,
      SyncErrorKind.unauthorized => l10n.syncErrorUnauthorized,
      SyncErrorKind.network => l10n.syncErrorNetwork,
      SyncErrorKind.server => l10n.syncErrorServer,
      SyncErrorKind.invalidResponse => l10n.syncErrorInvalidResponse,
      SyncErrorKind.format ||
      SyncErrorKind.unsupportedVersion => l10n.syncErrorFormat,
      SyncErrorKind.local => l10n.syncErrorLocal,
    };
  }

  Future<void> _saveConfig() async {
    await ref
        .read(syncSettingsProvider.notifier)
        .saveConfig(
          serverUrl: _urlController.text,
          token: _tokenController.text,
        );
  }

  Future<void> _probe() async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _status = null;
      _statusIsError = false;
    });
    await _saveConfig();
    try {
      final exists = await ref
          .read(syncServiceProvider)
          .probe(ref.read(syncSettingsProvider));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = exists ? l10n.syncProbeFound : l10n.syncProbeEmpty;
      });
    } on SyncException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = _errorMessage(error);
        _statusIsError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = l10n.syncErrorNetwork;
        _statusIsError = true;
      });
    }
  }

  Future<void> _sync() async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _status = null;
      _statusIsError = false;
    });
    await _saveConfig();
    try {
      final result = await ref
          .read(syncServiceProvider)
          .sync(ref.read(syncSettingsProvider));
      if (!mounted) return;
      await ref
          .read(syncSettingsProvider.notifier)
          .setLastSynced(DateTime.now().toUtc());
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = l10n.syncResultSummary(result.downloaded, result.uploaded);
      });
      showAppSnackBar(context, l10n.syncDone);
    } on SyncException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = _errorMessage(error);
        _statusIsError = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = l10n.syncErrorLocal;
        _statusIsError = true;
      });
    }
  }

  Future<void> _clearConfig() async {
    if (_busy) return;
    final l10n = context.l10n;
    final c = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.syncClearTitle),
        content: Text(l10n.syncClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('sync-clear-confirm'),
            style: FilledButton.styleFrom(backgroundColor: c.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(syncSettingsProvider.notifier).clearConfig();
    if (!mounted) return;
    _urlController.clear();
    _tokenController.clear();
    setState(() {
      _status = l10n.syncCleared;
      _statusIsError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final settings = ref.watch(syncSettingsProvider);
    final lastSynced = settings.lastSyncedAt;
    final lastSyncedText = lastSynced == null
        ? null
        : DateFormat.yMMMd(languageTagOf(context))
              .add_Hm()
              .format(lastSynced.toLocal());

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
                    title: l10n.syncTitle,
                    subtitle: l10n.syncSubtitle,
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
                                l10n.syncPrivacyTitle,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.syncPrivacyBody,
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
                              icon: AppIconsRegular.arrowClockwise,
                              size: 40,
                              radius: 11,
                              foreground: c.primaryBright,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(
                                l10n.syncConnectionSection,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          key: const Key('sync-url-field'),
                          controller: _urlController,
                          enabled: !_busy,
                          keyboardType: TextInputType.url,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.syncUrlLabel,
                            hintText: l10n.syncUrlHint,
                            prefixIcon: Icon(
                              AppIconsRegular.mapPin,
                              size: 18,
                              color: c.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const Key('sync-token-field'),
                          controller: _tokenController,
                          enabled: !_busy,
                          obscureText: _obscureToken,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.syncTokenLabel,
                            hintText: l10n.syncTokenHint,
                            prefixIcon: Icon(
                              AppIconsRegular.lockOpen,
                              size: 18,
                              color: c.textMuted,
                            ),
                            suffixIcon: TextButton(
                              key: const Key('sync-token-visibility'),
                              onPressed: _busy
                                  ? null
                                  : () => setState(
                                      () => _obscureToken = !_obscureToken,
                                    ),
                              child: Text(
                                _obscureToken
                                    ? l10n.syncShowToken
                                    : l10n.syncHideToken,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilledButton.icon(
                              key: const Key('sync-now-button'),
                              onPressed: _busy ? null : _sync,
                              icon: const Icon(
                                AppIconsRegular.arrowClockwise,
                                size: 17,
                              ),
                              label: Text(l10n.syncNow),
                            ),
                            OutlinedButton.icon(
                              key: const Key('sync-probe-button'),
                              onPressed: _busy ? null : _probe,
                              icon: const Icon(
                                AppIconsRegular.shieldCheck,
                                size: 17,
                              ),
                              label: Text(l10n.syncProbe),
                            ),
                            TextButton(
                              key: const Key('sync-clear-button'),
                              onPressed: _busy ? null : _clearConfig,
                              child: Text(l10n.syncClear),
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
                                l10n.syncWorking,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (_status != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _statusIsError
                                  ? c.dangerSurface
                                  : c.inputFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _statusIsError
                                    ? c.dangerBorder
                                    : c.outline,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  _statusIsError
                                      ? AppIconsRegular.warningCircle
                                      : AppIconsRegular.checkCircle,
                                  size: 18,
                                  color: _statusIsError ? c.danger : c.accent,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _status!,
                                    key: const Key('sync-status'),
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color: _statusIsError
                                              ? c.danger
                                              : c.text,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (lastSyncedText != null) ...[
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Icon(
                                AppIconsRegular.clock,
                                size: 15,
                                color: c.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  l10n.syncLastSync(lastSyncedText),
                                  key: const Key('sync-last-synced'),
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: c.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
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
                                l10n.syncHelpTitle,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.syncHelpBody,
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
