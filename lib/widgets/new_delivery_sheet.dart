import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
                      'New Delivery',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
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
                decoration: const InputDecoration(
                  labelText: 'Recipient Name',
                  hintText: 'e.g. Kamran Mammadov',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Recipient name is required.';
                  }
                  if (trimmed.length < 2) {
                    return 'Enter at least 2 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                textInputAction: TextInputAction.next,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Delivery Address',
                  hintText: 'Street, building, apartment, city',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Delivery address is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedEta,
                decoration: const InputDecoration(
                  labelText: 'Estimated Delivery Time',
                  prefixIcon: Icon(Icons.access_time_rounded),
                  border: OutlineInputBorder(),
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
                decoration: const InputDecoration(
                  labelText: 'Delivery Fee (\$)',
                  hintText: 'e.g. 5.50',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim().replaceAll(',', '.') ?? '';
                  if (trimmed.isEmpty) {
                    return 'Delivery fee is required.';
                  }
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null || !parsed.isFinite || parsed <= 0) {
                    return 'Enter a valid amount greater than 0.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesController,
                textInputAction: TextInputAction.done,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Delivery Notes (Optional)',
                  hintText: 'e.g. Gate code, call on arrival, fragile item',
                  prefixIcon: Icon(Icons.sticky_note_2_outlined),
                  border: OutlineInputBorder(),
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
                label: Text(_isSubmitting ? 'Creating...' : 'Create Delivery'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
