// lib/main.dart
// Punto de entrada de la aplicación SmartCare & GeoTracker
// Inicializa y conecta los módulos a través del Orquestador Central (SSD)

import 'package:flutter/material.dart';
import 'core/orchestrator/app_orchestrator.dart';
import 'modules/sensor_iot/sensor_service_interface.dart';
import 'modules/cloud_comms/cloud_service_interface.dart';
import 'modules/presentation/screens/home_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Instanciar Orquestador Central
  final orchestrator = AppOrchestrator();

  // 2. Inicializar Módulo 1 (Sensores IoT)
  final sensorService = MockSensorIoTService();
  await sensorService.startListening();

  // 3. Inicializar Módulo 2 (Cloud & MQTT)
  final cloudService = MockCloudCommsService();
  await cloudService.connect(broker: 'broker.hivemq.com', port: 1883);

  // 4. Conectar escucha de comandos del Orquestador hacia Cloud
  orchestrator.commandsStream.listen((command) {
    cloudService.sendCommand(command);
  });

  runApp(const SmartTrackerCareApp());
}

class SmartTrackerCareApp extends StatelessWidget {
  const SmartTrackerCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartCare & GeoTracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A365D)),
        useMaterial3: true,
      ),
      home: const HomeDashboardScreen(),
    );
  }
}
