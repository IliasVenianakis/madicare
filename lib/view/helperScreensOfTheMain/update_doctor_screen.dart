import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/doctor_form/doctor_form_cubit.dart';
import '../../bloc/doctors/doctors_bloc.dart';
import '../../controller/appBar/forth_App_bar_delete_icon.dart';
import '../../controller/buttons/bigMainButtons/bigMainButton.dart';
import '../../controller/edit_Screen_componets/edit_date_time_card.dart';
import '../../controller/edit_Screen_componets/edit_image_card.dart';
import '../../controller/edit_Screen_componets/edit_screen_cards/name_card.dart';
import '../../controller/models/simpleNavigator.dart';
import '../../data/models/doctor.dart';

/// Edits or deletes a saved doctor.
///
/// Each card writes into the [DoctorFormCubit]; "Save" hands the result to
/// the [DoctorsBloc], which stores it, re-schedules the appointment
/// reminder and updates the doctor-patient connection.
class UpdateDoctorScreen extends StatefulWidget {
  const UpdateDoctorScreen({Key? key, required this.doctor}) : super(key: key);

  final Doctor doctor;

  static const String id = 'UpdateDoctorScreen';

  @override
  State<UpdateDoctorScreen> createState() => _UpdateDoctorScreenState();
}

class _UpdateDoctorScreenState extends State<UpdateDoctorScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DoctorFormCubit>().loadFrom(widget.doctor);
  }

  void _update(Doctor Function(Doctor d) change) =>
      context.read<DoctorFormCubit>().update(change);

  void _updateInt(String text, Doctor Function(Doctor d, int v) change) {
    final value = int.tryParse(text);
    if (value != null) _update((d) => change(d, value));
  }

  void _save() {
    context.read<DoctorsBloc>().add(DoctorSaved(context.read<DoctorFormCubit>().state));
    navigatorToTheScreenHolder(context, 1);
  }

  void _delete() {
    context.read<DoctorsBloc>().add(DoctorDeleted(widget.doctor.id));
    navigatorToTheScreenHolder(context, 1);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: ForthAppBarWithDeleteIcon(
        onTapDelete: _delete,
        medicine: 'Edit Doctor',
        myIcon: Icons.cancel,
        onTap: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          Expanded(
            child: SizedBox(
              height: double.infinity,
              width: double.infinity,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(top: 30.0, left: 20, right: 20),
                  child: Column(children: <Widget>[
                    EditImageCard(imagePath: d.imagePath),
                    NameCard(
                      inputType: InputType.defaultInput,
                      medicineName: d.name,
                      hintText: 'Babis',
                      title: 'Name',
                      onMedicineNameChanged: (v) => _update((x) => x.copyWith(name: v)),
                    ),
                    NameCard(
                      inputType: InputType.defaultInput,
                      medicineName: d.surname,
                      hintText: 'Soygias',
                      title: 'Surname',
                      onMedicineNameChanged: (v) =>
                          _update((x) => x.copyWith(surname: v)),
                    ),
                    NameCard(
                      inputType: InputType.onlyDigits,
                      medicineName: d.phoneNumber.toString(),
                      hintText: '6969696969',
                      wordLength: 10,
                      title: 'Phone Number',
                      onMedicineNameChanged: (v) =>
                          _updateInt(v, (x, n) => x.copyWith(phoneNumber: n)),
                    ),
                    NameCard(
                      inputType: InputType.defaultInput,
                      medicineName: d.job,
                      hintText: 'Surgeon',
                      title: 'Job',
                      onMedicineNameChanged: (v) => _update((x) => x.copyWith(job: v)),
                    ),
                    NameCard(
                      inputType: InputType.email,
                      medicineName: d.mail,
                      hintText: 'Babis_Soygias@gmail.com',
                      title: 'Mail',
                      onMedicineNameChanged: (v) =>
                          _update((x) => x.copyWith(mail: v.trim())),
                    ),
                    NameCard(
                      inputType: InputType.defaultInput,
                      medicineName: d.city,
                      hintText: 'Heraklion',
                      title: 'City',
                      onMedicineNameChanged: (v) => _update((x) => x.copyWith(city: v)),
                    ),
                    NameCard(
                      inputType: InputType.onlyDigits,
                      medicineName: d.postalCode.toString(),
                      hintText: '69696',
                      wordLength: 5,
                      title: 'Postal Code',
                      onMedicineNameChanged: (v) =>
                          _updateInt(v, (x, n) => x.copyWith(postalCode: n)),
                    ),
                    NameCard(
                      inputType: InputType.defaultInput,
                      medicineName: d.street,
                      hintText: 'Gergery',
                      title: 'Street',
                      onMedicineNameChanged: (v) =>
                          _update((x) => x.copyWith(street: v)),
                    ),
                    NameCard(
                      inputType: InputType.onlyDigits,
                      medicineName: d.streetNumber.toString(),
                      hintText: '30',
                      title: 'Street Number',
                      onMedicineNameChanged: (v) =>
                          _updateInt(v, (x, n) => x.copyWith(streetNumber: n)),
                    ),
                    EditDateAndHour(myDateTime: d.appointmentDate),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ),
      // Always visible at the bottom, also with a card expanded
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            heightFactor: 1,
            child: CustomElevatedButton(buttonText: 'Save', onPressed: _save),
          ),
        ),
      ),
    );
  }
}
