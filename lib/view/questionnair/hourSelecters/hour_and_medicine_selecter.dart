import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/medicine_form/medicine_form_cubit.dart';
import '../../../core/formatters.dart';

import '../screens_variants/select_quantity/edit_quantiny.dart';
import 'single_hour_selecter_pop.dart';

class HourAndMedicinSelecter extends StatefulWidget {
  late int timeFirstHalf; // Hour portion of reminder
  late int timeSecondHalf; // Minute portion of reminder
  late String timePmAm; // AM/PM label
  int myPointer; // Index to identify this specific reminder in the form

  HourAndMedicinSelecter(
      {super.key,
        required this.timeFirstHalf,
        required this.timeSecondHalf,
        required this.timePmAm,
        required this.myPointer});

  @override
  State<HourAndMedicinSelecter> createState() => _HourAndMedicinSelecterState();
}

class _HourAndMedicinSelecterState extends State<HourAndMedicinSelecter>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.85, // Row width
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              // -------- Time display box --------
              GestureDetector(
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.05,
                  width: MediaQuery.of(context).size.width * 0.30,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 178, 177, 177), // Background color
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: widget.timeFirstHalf < 13
                        ? Text(
                      // Format AM time
                      "${widget.timeFirstHalf.toString().padLeft(2, '0')}:${widget.timeSecondHalf.toString().padLeft(2, '0')} ${widget.timePmAm = 'AM'}",
                      style: const TextStyle(
                          color: Colors.white, fontSize: 24),
                    )
                        : Text(
                      // Format PM time
                      "${(widget.timeFirstHalf - 12).toString().padLeft(2, '0')}:${widget.timeSecondHalf.toString().padLeft(2, '0')} ${widget.timePmAm = 'PM '}",
                      style: const TextStyle(
                          color: Colors.white, fontSize: 24),
                    ),
                  ),
                ),
                onTap: () async {
                  // Navigate to pop-up time picker
                  await Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation1, animation2) =>
                          PopTimeScreenQ(
                            myPointer: widget.myPointer, // Pass pointer for mapping
                          ),
                      transitionDuration: Duration.zero, // No transition
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );

                  setState(() {
                    // Update local hour/minute after returning
                    var reminderTime =
                    context.read<MedicineFormCubit>().state.reminderTime(widget.myPointer);
                    if (reminderTime != null) {
                      widget.timeFirstHalf = reminderTime.hour;
                      widget.timeSecondHalf = reminderTime.minute;
                    } else {
                      log('Reminder time is null for how ManyTimers ');
                    }
                  });
                },
              ),

              // -------- Quantity display box --------
              GestureDetector(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.05,
                  width: MediaQuery.of(context).size.width * 0.40,
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        context.read<MedicineFormCubit>().state.dose(
                            widget.myPointer) !=
                            null
                            ? Text(
                          // Show quantity + medicine type if set
                          "${context.read<MedicineFormCubit>().state.dose(widget.myPointer)} ${doseUnit(context.read<MedicineFormCubit>().state.type)}",
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24),
                        )
                            : Text(
                          // Default display if quantity not set
                          "0 ${context.read<MedicineFormCubit>().state.type}",
                          style: const TextStyle(
                              color: Colors.white, fontSize: 24),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down, // Indicate tappable
                          size: 40,
                        )
                      ],
                    ),
                  ),
                ),
                onTap: () async {
                  // Navigate to quantity editing pop-up
                  await Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation1, animation2) =>
                          EditQuantity(
                            myPointer: widget.myPointer, // Pass pointer for mapping
                          ),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );

                  setState(() {}); // Refresh UI after returning
                },
              )
            ],
          ),
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.85,
          child: const Divider(
            height: 30,
            thickness: 1,
            color: Colors.black, // Divider under each reminder row
          ),
        ),
      ],
    );
  }
}
