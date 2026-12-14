import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth/auth_bloc.dart';
import 'bloc/doctor_form/doctor_form_cubit.dart';
import 'bloc/doctors/doctors_bloc.dart';
import 'bloc/medicine_form/medicine_form_cubit.dart';
import 'bloc/medicines/medicines_bloc.dart';
import 'bloc/navigation/navigation_cubit.dart';
import 'bloc/sync/sync_cubit.dart';
import 'controller/theme/themes.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/connection_repository.dart';
import 'data/repositories/doctor_repository.dart';
import 'data/repositories/drug_search_repository.dart';
import 'data/repositories/medicine_repository.dart';
import 'data/repositories/session_store.dart';
import 'data/repositories/user_repository.dart';
import 'notifications/appointment_scheduler.dart';
import 'notifications/medicine_reminder_scheduler.dart';
import 'notifications/notification_service.dart';
import 'view/LogInOut/logIn.dart';
import 'view/main_screen_holder.dart';

/// Builds the object graph once: repositories -> blocs -> UI.
///
///   UI (view/)  --events-->  Blocs / Cubits (bloc/)  -->  Repositories (data/)
///        ^                         |                       local JSON + Firestore
///        +-------- states ---------+                  Schedulers (notifications/)
class MedicareApp extends StatefulWidget {
  const MedicareApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  State<MedicareApp> createState() => _MedicareAppState();
}

class _MedicareAppState extends State<MedicareApp> {
  // Created once for the lifetime of the app.
  final users = UserRepository();
  final medicines = MedicineRepository();
  final doctors = DoctorRepository();
  final connections = ConnectionRepository();
  final reminders = MedicineReminderScheduler();
  final appointments = AppointmentScheduler();
  final drugs = DrugSearchRepository();
  late final auth = AuthRepository(users: users, session: SessionStore());

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: users),
        RepositoryProvider.value(value: medicines),
        RepositoryProvider.value(value: doctors),
        RepositoryProvider.value(value: connections),
        RepositoryProvider.value(value: auth),
        RepositoryProvider.value(value: reminders),
        RepositoryProvider.value(value: appointments),
        RepositoryProvider.value(value: drugs),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => NavigationCubit()),
          BlocProvider(create: (_) => MedicineFormCubit()),
          BlocProvider(create: (_) => DoctorFormCubit()),
          BlocProvider(
            create: (_) => AuthBloc(
              auth: auth,
              users: users,
              medicines: medicines,
              doctors: doctors,
              connections: connections,
              reminders: reminders,
              appointments: appointments,
            )..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (_) =>
                MedicinesBloc(repository: medicines, reminders: reminders),
          ),
          BlocProvider(
            create: (_) => DoctorsBloc(
              repository: doctors,
              connections: connections,
              appointments: appointments,
            ),
          ),
          BlocProvider(
            create: (_) => SyncCubit(
              medicines: medicines,
              doctors: doctors,
              users: users,
              connections: connections,
              reminders: reminders,
              appointments: appointments,
            ),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Notifications that ask to open a tab (tap on a reminder, "Info").
    NotificationService.openTab = (tab) {
      MedicareApp.navigatorKey.currentState?.popUntil((r) => r.isFirst);
      context.read<NavigationCubit>().select(tab);
    };
    _lifecycle = AppLifecycleListener(onResume: () {
      if (!context.read<AuthBloc>().state.isAuthenticated) return;
      // Pick up "take" presses made while the app was in the background.
      context.read<MedicinesBloc>().add(const MedicinesRefreshed());
      context.read<SyncCubit>().syncNow();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    NotificationService.openTab = null;
    super.dispose();
  }

  void _show(String? message) {
    if (message == null || message.isEmpty) return;
    MedicareApp.messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        backgroundColor: const Color(0xFF3874EA),
        content: Text(message,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Session started / ended: load or clear everything that depends on it.
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) => a.status != b.status || a.email != b.email,
          listener: (context, state) {
            if (state.isAuthenticated) {
              context.read<NavigationCubit>().select(NavigationCubit.home);
              context.read<MedicinesBloc>().add(MedicinesStarted(state.email));
              context.read<DoctorsBloc>().add(DoctorsStarted(state.email));
              context.read<SyncCubit>().start(state.email);
              NotificationService.requestPermissionIfNeeded();
            } else if (state.status == AuthStatus.unauthenticated) {
              context.read<SyncCubit>().stop();
              context.read<MedicinesBloc>().add(const MedicinesCleared());
              context.read<DoctorsBloc>().add(const DoctorsCleared());
              context.read<MedicineFormCubit>().reset();
              MedicareApp.navigatorKey.currentState?.popUntil((r) => r.isFirst);
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) => a.messageId != b.messageId,
          listener: (context, state) => _show(state.message),
        ),
        // A sync finished: reload what the screens show.
        BlocListener<SyncCubit, SyncState>(
          listenWhen: (a, b) => a.revision != b.revision,
          listener: (context, state) {
            context.read<MedicinesBloc>().add(const MedicinesRefreshed());
            context.read<DoctorsBloc>().add(const DoctorsRefreshed());
            final profile = state.profile;
            if (profile != null) {
              context.read<AuthBloc>().add(ProfileSynced(profile));
            }
          },
        ),
        BlocListener<SyncCubit, SyncState>(
          listenWhen: (a, b) => a.messageId != b.messageId,
          listener: (context, state) => _show(state.message),
        ),
        BlocListener<MedicinesBloc, MedicinesState>(
          listenWhen: (a, b) => b.error != null && a.error != b.error,
          listener: (context, state) => _show(state.error),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, theme) => MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: MedicareApp.navigatorKey,
          scaffoldMessengerKey: MedicareApp.messengerKey,
          themeMode: theme.themeMode,
          theme: lightThemeData(context),
          darkTheme: darkThemeData(context),
          home: BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (a, b) => a.status != b.status,
            builder: (context, state) => switch (state.status) {
              AuthStatus.unknown => const Scaffold(
                  body: Center(child: CircularProgressIndicator())),
              AuthStatus.authenticated => const MainScreenHolder(),
              AuthStatus.unauthenticated => const LoginScreen(),
            },
          ),
        ),
      ),
    );
  }
}
