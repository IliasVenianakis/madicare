import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A dialog to select a duration (number of days) for medicine.
/// Supports both DateTime and integer inputs via factory constructors.
class SelecterOfMedicineDurationDialog extends StatefulWidget {
  final dynamic initialDuration; // Can be int or DateTime.day
  final String title;
  String subText;

  /// Factory constructor to create the dialog from a DateTime object
  factory SelecterOfMedicineDurationDialog.fromDateTime({
    Key? key,
    required DateTime initialDuration,
    required String title,
    required String subText,
  }) {
    // Uses the day of the DateTime as the initial duration
    return SelecterOfMedicineDurationDialog._(
      key: key,
      initialDuration: initialDuration.day,
      title: title,
      subText: subText,
    );
  }

  /// Factory constructor to create the dialog from an integer
  factory SelecterOfMedicineDurationDialog.fromInteger({
    Key? key,
    required int initialDuration,
    required String title,
    required String subText,
    int? bob, // optional extra parameter, unused
  }) {
    return SelecterOfMedicineDurationDialog._(
      key: key,
      initialDuration: initialDuration,
      title: title,
      subText: subText,
    );
  }

  /// Private constructor used by the factories
  SelecterOfMedicineDurationDialog._({
    Key? key,
    required this.subText,
    required this.title,
    required this.initialDuration,
  }) : super(key: key);

  @override
  State<SelecterOfMedicineDurationDialog> createState() =>
      _SelecterOfMedicineDurationDialogState();
}

class _SelecterOfMedicineDurationDialogState
    extends State<SelecterOfMedicineDurationDialog> {
  late TextEditingController durationController; // Controller for text input
  Timer? timer; // Timer used for long-press auto increment/decrement

  @override
  void initState() {
    super.initState();
    // Initialize text field with the initial duration value
    durationController = TextEditingController(
      text: widget.initialDuration.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      contentPadding: const EdgeInsets.all(0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
          width: MediaQuery.of(context).size.width * 0.8,
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.only(top: 60.0),
              child: Column(
                children: [
                  // Dialog title
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  // Subtext
                  Text(
                    widget.subText,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Row with decrement button, text input, increment button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Decrement button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            int currentValue =
                                int.tryParse(durationController.text) ?? 0;
                            if (currentValue > 0) {
                              durationController.text =
                                  (currentValue - 1).toString();
                            }
                          });
                        },
                        onLongPress: () {
                          // Auto decrement while holding
                          timer = Timer.periodic(
                              const Duration(milliseconds: 50), (timer) {
                            setState(() {
                              int currentValue =
                                  int.tryParse(durationController.text) ?? 0;
                              if (currentValue > 0) {
                                durationController.text =
                                    (currentValue - 1).toString();
                              }
                            });
                          });
                        },
                        onLongPressEnd: (_) {
                          timer?.cancel(); // Stop auto decrement
                        },
                        child: const Icon(Icons.remove),
                      ),

                      // Text input for manual duration
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.15,
                        child: TextFormField(
                          controller: durationController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          textAlign: TextAlign.center,
                        ),
                      ),

                      // Increment button
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            int currentValue =
                                int.tryParse(durationController.text) ?? 0;
                            durationController.text =
                                (currentValue + 1).toString();
                          });
                        },
                        onLongPress: () {
                          // Auto increment while holding
                          timer = Timer.periodic(
                              const Duration(milliseconds: 50), (timer) {
                            setState(() {
                              int currentValue =
                                  int.tryParse(durationController.text) ?? 0;
                              durationController.text =
                                  (currentValue + 1).toString();
                            });
                          });
                        },
                        onLongPressEnd: (_) {
                          timer?.cancel(); // Stop auto increment
                        },
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  // Action buttons at the bottom
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Cancel button closes dialog without returning value
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 16.0, right: 16),
                          child: InkWell(
                            onTap: () {
                              // Return the selected value to the caller
                              Navigator.pop(
                                  context,
                                  int.parse(
                                      durationController.text)); // Returns int
                            },
                            child: const Text('Set'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel(); // Cancel any running timer
    super.dispose();
  }
}
