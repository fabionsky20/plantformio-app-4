import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/utils/installation_id.dart';
import 'services/ble_service.dart';
import 'services/api_service.dart';
import 'presentation/blocs/device/device_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Preload installation ID
  await InstallationId.preload();

  // Create services
  final bleService = BleService();
  final apiService = ApiService();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BleService>.value(value: bleService),
        RepositoryProvider<ApiService>.value(value: apiService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DeviceBloc>(
            create: (context) => DeviceBloc(
              apiService: context.read<ApiService>(),
            )..add(const DeviceLoadAll()),
          ),
        ],
        child: const PlantMonitorApp(),
      ),
    ),
  );
}