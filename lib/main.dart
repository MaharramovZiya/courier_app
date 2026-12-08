import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/delivery_provider.dart';
import 'screens/home_screen.dart';
import 'services/courier_service.dart';

void main() {
  runApp(const CourierApp());
}

class CourierApp extends StatelessWidget {
  const CourierApp({super.key, this.service});

  final CourierService? service;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DeliveryProvider>(
      create: (_) => DeliveryProvider(service: service)..loadOrders(),
      child: MaterialApp(
        title: 'Courier Tracker',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
