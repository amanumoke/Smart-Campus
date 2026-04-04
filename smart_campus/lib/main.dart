import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'services/storage_service.dart';
import 'services/auth_provider.dart';
import 'services/schedule_provider.dart';
import 'services/notes_provider.dart';
import 'services/notification_provider.dart';
import 'services/assistant_provider.dart';
import 'services/theme_provider.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/dashboard/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Init local storage
  await StorageService.init();

  runApp(const SmartCampusApp());
}

class SmartCampusApp extends StatelessWidget {
  const SmartCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ScheduleProvider()),
        ChangeNotifierProvider(create: (_) => NotesProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => AssistantProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (_, themeProvider, __) {
          return MaterialApp(
            title: 'Smart Campus',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: _getInitialRoute(),
            routes: {
              AppConstants.routeOnboarding: (_) => const OnboardingScreen(),
              AppConstants.routeLogin: (_) => const LoginScreen(),
              AppConstants.routeRegister: (_) => const RegisterScreen(),
              AppConstants.routeHome: (_) => const HomeShell(),
            },
          );
        },
      ),
    );
  }

  String _getInitialRoute() {
    if (!StorageService.isOnboardingDone()) return AppConstants.routeOnboarding;
    if (!StorageService.isLoggedIn()) return AppConstants.routeLogin;
    return AppConstants.routeHome;
  }
}
