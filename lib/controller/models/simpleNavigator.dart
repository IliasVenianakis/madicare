import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/navigation/navigation_cubit.dart';
import '../../view/questionnair/mainScreensQuestionnair/fifth_screen_select_hours.dart';

/// Pushes a new screen onto the navigation stack without any animation.
void navigateToScreen(BuildContext context, WidgetBuilder builder,
    {String? name}) {
  Navigator.push(
    context,
    PageRouteBuilder(
      settings: RouteSettings(name: name),
      pageBuilder: (context, animation1, animation2) => builder(context),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

/// Same as [navigateToScreen] but waits until the pushed screen is closed.
Future<T?> futureNavigateToScreen<T>(
    BuildContext context, WidgetBuilder builder) {
  return Navigator.push<T>(
    context,
    PageRouteBuilder(
      pageBuilder: (context, animation1, animation2) => builder(context),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

/// Goes back to the main screen and shows tab [screenNumber]
/// (0 home, 1 doctors, 2 medicines, 3 settings).
void navigatorToTheScreenHolder(BuildContext context, int screenNumber) {
  context.read<NavigationCubit>().select(screenNumber);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// Same as [navigatorToTheScreenHolder].
void pushReplacementNavigationMainScreen(BuildContext context, int screenValue) =>
    navigatorToTheScreenHolder(context, screenValue);

/// Opens the "Almost done" summary of the medicine questionnaire.
void openSummary(BuildContext context) =>
    navigateToScreen(context, (_) => const FifthScreenQ(), name: FifthScreenQ.id);

/// Returns to the summary after an optional step (duration, refill,
/// instructions) instead of stacking a new copy of it.
void returnToSummary(BuildContext context) {
  final navigator = Navigator.of(context);
  var found = false;
  navigator.popUntil((route) {
    if (route.settings.name == FifthScreenQ.id) found = true;
    return found || route.isFirst;
  });
  if (!found) {
    navigator.push(PageRouteBuilder(
      settings: const RouteSettings(name: FifthScreenQ.id),
      pageBuilder: (_, __, ___) => const FifthScreenQ(),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ));
  }
}
