import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/dates.dart';
import '../../data/models/doctor.dart';

/// The doctor being added or edited. Saving is done by [DoctorsBloc].
class DoctorFormCubit extends Cubit<Doctor> {
  DoctorFormCubit() : super(_empty(0));

  static Doctor _empty(int id) => Doctor(
        id: id,
        owner: '',
        name: '',
        surname: '',
        appointmentDate: kNoEndDate,
      );

  void startNew(int id) => emit(_empty(id));

  void loadFrom(Doctor doctor) => emit(doctor);

  void update(Doctor Function(Doctor current) change) => emit(change(state));

  void setImage(String path) => emit(state.copyWith(imagePath: path));

  void setAppointment(DateTime date) =>
      emit(state.copyWith(appointmentDate: date));

  void clearAppointment() => emit(state.copyWith(appointmentDate: kNoEndDate));
}
