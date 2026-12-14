import 'package:flutter_bloc/flutter_bloc.dart';

/// Selected tab of the main screen: 0 home, 1 doctors, 2 medicines,
/// 3 settings. Lets notifications and other screens switch tab without
/// pushing another MainScreenHolder.
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  static const home = 0;
  static const doctors = 1;
  static const medicines = 2;
  static const settings = 3;

  void select(int tab) => emit(tab);
}
