import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/delivery_provider.dart';

class NewDeliverySheet extends StatefulWidget {
  const NewDeliverySheet({super.key});

  @override
  State<NewDeliverySheet> createState() => _NewDeliverySheetState();
}

class _NewDeliverySheetState extends State<NewDeliverySheet> {
  static const List<String> _etaPresets = [
    '15 mins',
    '30 mins',
    '45 mins',
    '1 hour',
    '2 hours',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _feeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _selectedEta = _etaPresets[1];
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _recipientController.dispose();
    _addressController.dispose();
    _feeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final fee = double.parse(_feeController.text.trim().replaceAll(',', '.'));
    final provider = context.read<DeliveryProvider>();
    final created = await provider.addOrder(
      recipientName: _recipientController.text.trim(),
      address: _addressController.text.trim(),
      estimatedTime: _selectedEta,
      fee: fee,
      notes: _notesController.text.trim(),
    );

    if (!mounted) return;

    if (created == null) {
      setState(() {
        _isSubmitting = false;
        _submitError =
            provider.errorMessage ?? 'Could not create delivery. Please retry.';
      });
      return;
    }

    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.newDelivery,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: _isSubmitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _recipientController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.recipientNameLabel,
                  hintText: 'e.g. Kamran Mammadov',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return l10n.recipientRequired;
                  }
                  if (trimmed.length < 2) {
                    return l10n.minTwoChars;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                textInputAction: TextInputAction.next,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.deliveryAddressLabel,
                  hintText: 'Street, building, apartment, city',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return l10n.addressRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedEta,
                decoration: InputDecoration(
                  labelText: l10n.estimatedDeliveryTimeLabel,
                  prefixIcon: const Icon(Icons.access_time_rounded),
                  border: const OutlineInputBorder(),
                ),
                items: _etaPresets
                    .map(
                      (eta) => DropdownMenuItem<String>(
                        value: eta,
                        child: Text(eta),
                      ),
                    )
                    .toList(),
                onChanged: _isSubmitting
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _selectedEta = value);
                        }
                      },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _feeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.deliveryFeeLabel,
                  hintText: 'e.g. 5.50',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim().replaceAll(',', '.') ?? '';
                  if (trimmed.isEmpty) {
                    return l10n.feeRequired;
                  }
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null || !parsed.isFinite || parsed <= 0) {
                    return l10n.feePositiveError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                textInputAction: TextInputAction.done,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.deliveryNotesOptionalLabel,
                  hintText: 'e.g. Gate code, call on arrival, fragile item',
                  prefixIcon: const Icon(Icons.sticky_note_2_outlined),
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _submitError!,
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_box_outlined),
                label: Text(
                  _isSubmitting ? l10n.creating : l10n.createDelivery,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
