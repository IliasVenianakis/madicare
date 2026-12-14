import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medicare/controller/timePicker/timePickerWidget.dart';

/// Dialog widget to select a medication time and quantity.
class HourAndQuantitySimpleDialog extends StatefulWidget {
  /// Initial time for the dose
  final DateTime initialDateTime;

  /// Initial quantity of the dose
  final int initialQuantity;

  const HourAndQuantitySimpleDialog({
    Key? key,
    required this.initialDateTime,
    required this.initialQuantity,
  }) : super(key: key);

  @override
  State<HourAndQuantitySimpleDialog> createState() =>
      _HourAndQuantitySimpleDialogState();
}

class _HourAndQuantitySimpleDialogState
    extends State<HourAndQuantitySimpleDialog> {
  /// Controller for the quantity input field
  late TextEditingController _quantityController;

  /// Selected time for the dose
  late DateTime _selectedDateTime;

  @override
  void initState() {
    super.initState();
    // Initialize controller with the initial quantity
    _quantityController =
        TextEditingController(text: widget.initialQuantity.toString());

    // Initialize the selected time with the initial time
    _selectedDateTime = widget.initialDateTime;
  }

  @override
  void dispose() {
    // Dispose of the controller to free resources
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            children: [
              // Title for the time picker section
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Text(
                  'When do you need to take this dose?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              // Custom time picker widget
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.35,
                child: TimePickerWidget(
                  initialTime: _selectedDateTime,
                  onTimeChange: (time) => setState(() => _selectedDateTime = time),
                ),
              ),

              const SizedBox(height: 8),

              // Label for quantity input
              const Text(
                'How many do you take?',
                style: TextStyle(fontSize: 16),
              ),

              // Quantity input field
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.2,
                child: TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly, // Only digits allowed
                    LengthLimitingTextInputFormatter(3),   // Max 3 digits
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Action buttons (Cancel / Set)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Cancel button closes the dialog without saving
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(width: 16),

                  // Set button saves the selected time and quantity
                  InkWell(
                    onTap: () {
                      // Return (time, quantity) to the caller.
                      Navigator.pop<(DateTime, int)>(context, (
                        _selectedDateTime,
                        int.tryParse(_quantityController.text) ?? 0,
                      ));
                    },
                    child: const Text(
                      'Set',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
