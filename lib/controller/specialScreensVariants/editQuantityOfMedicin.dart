
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/medicine_form/medicine_form_cubit.dart';
import 'package:medicare/view/questionnair/screens_variants/select_quantity/edit_quantiny.dart';

/// A widget to display and edit the quantity of medicine to take
class EditQuantityWidget extends StatefulWidget {
  // Index or pointer to identify which medicine this widget refers to
  int myPointer;

  // Will hold the updated result after editing the quantity
  var result;

  EditQuantityWidget({
    super.key,
    required this.myPointer,
  });

  @override
  State<EditQuantityWidget> createState() => _EditQuantityWidgetState();
}

class _EditQuantityWidgetState extends State<EditQuantityWidget> {
  /// Get the current quantity of medicine for display
  int? valueForDisplay1() {
    // If the form has no value, default to 0
    if (context.read<MedicineFormCubit>().state.dose(widget.myPointer) == null) {
      return 0;
    }
    // Otherwise, fetch the actual value
    return context.read<MedicineFormCubit>().state.dose(widget.myPointer);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 36, right: 36),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Label "Take"
          const Text(
            'Take',
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          ),

          // Display current quantity with medicine type
          Text(
            '${valueForDisplay1()} ${context.read<MedicineFormCubit>().state.type}(S) ',
            style: const TextStyle(
                fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.bold),
          ),

          // Edit icon to allow editing the quantity
          GestureDetector(
            child: const Icon(Icons.edit),
            onTap: () async {
              // Navigate to EditQuantity screen
              final result = await Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation1, animation2) =>
                      EditQuantity(
                        myPointer: widget.myPointer,
                      ),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
              );

              // Update widget state with the result from EditQuantity
              setState(() {
                widget.result = result;
              });
            },
          ),
        ],
      ),
    );
  }
}
