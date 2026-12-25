import 'package:flutter/material.dart';

import 'models/daily_plan.dart';
import 'screens/daily_plan_screen.dart';

/// Preview of the owner screen with SAMPLE data only.
/// Run with: flutter run -t lib/main_daily_plan.dart
/// Not linked from the customer app: it needs owner sign-in (FR-13) first.
void main() {
  final today = DateTime.now();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFD7375A),
      ),
      home: DailyPlanScreen(
        initialDate: today,
        products: const [
          Product(id: 'p1', name: 'Strawberry Cloud Cake'),
          Product(id: 'p2', name: 'Vanilla Cupcake Box (6)'),
        ],
        orders: [
          OrderLine(
            productId: 'p2',
            quantity: 12,
            status: 'Order Confirmed',
            dueDate: today,
          ),
        ],
      ),
    ),
  );
}
