import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../providers/delivery_provider.dart';

/// Lifecycle-safe dialog for pasting and restoring a validated JSON backup.
class ImportJsonDialog extends StatefulWidget {
  const ImportJsonDialog({super.key, required this.provider});

  final DeliveryProvider provider;

  @override
  State<ImportJsonDialog> createState() => _ImportJsonDialogState();
}

class _ImportJsonDialogState extends State<ImportJsonDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isRestoring = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text;
    if (text != null && text.isNotEmpty) {
      setState(() {
        _controller.text = text;
        _errorText = null;
      });
    }
  }

  Future<void> _restore() async {
    if (_isRestoring) return;
    setState(() {
      _isRestoring = true;
      _errorText = null;
    });

    final count = await widget.provider.importBackupJson(_controller.text);
    if (!mounted) return;

    if (count == null) {
      setState(() {
        _isRestoring = false;
        _errorText = widget.provider.errorMessage ?? 'Invalid backup JSON.';
      });
      return;
    }

    Navigator.of(context).pop(count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.restoreJsonTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: l10n.restoreJsonHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _isRestoring ? null : _pasteClipboard,
                  icon: const Icon(Icons.content_paste_rounded, size: 16),
                  label: Text(l10n.pasteFromClipboard),
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 6),
                Text(
                  _errorText!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isRestoring ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isRestoring ? null : _restore,
          child: Text(_isRestoring ? l10n.updating : l10n.restoreAction),
        ),
      ],
    );
  }
}
