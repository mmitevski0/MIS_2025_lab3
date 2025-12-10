import 'package:flutter/material.dart';
import 'screens/home.dart';
import 'screens/meals.dart';
import 'screens/favorites.dart';
import 'screens/meal_details.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:mis_lab2/services/firebase_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseApi().initNotifications();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe App',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      initialRoute: "/",
      routes: {
        "/": (context) => const HomeScreen(),
        '/favorites': (context) => const FavoritesScreen(),

        MealsScreen.routeName: (context) {
          final categoryName = ModalRoute.of(context)!.settings.arguments as String;
          return MealsScreen(categoryName: categoryName);
        },

        MealDetailsScreen.routeName: (context) {
          final mealId = ModalRoute.of(context)!.settings.arguments as int;
          return MealDetailsScreen(mealId: mealId);
        },
      },
    );
  }
}