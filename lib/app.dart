import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/home/home_screen.dart';

/// Main application widget
class PlantMonitorApp extends StatelessWidget {
  const PlantMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    // NOTA: DeviceBloc è già fornito in main.dart
    // NON creare un altro MultiBlocProvider qui!
    return MaterialApp(
      title: 'PlantMonitor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const HomeScreen(),
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );

      case '/alerts':
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Alerts - Coming Soon')),
          ),
        );

      case '/settings':
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Settings - Coming Soon')),
          ),
        );

      default:
        if (settings.name?.startsWith('/device/') ?? false) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Device Detail - Coming Soon')),
            ),
          );
        }

        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
    }
  }
}