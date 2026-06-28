import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // This is the critical new import!
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // We are now explicitly passing the configuration options.
  // This tells Chrome, Android, and iOS exactly how to connect to your database.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase Initialization Alert: ${e.toString()}');
  }

  runApp(
    const ProviderScope(
      child: RationSaaSApp(),
    ),
  );
}

class RationSaaSApp extends ConsumerWidget {
  const RationSaaSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Ration PDS Manager',
      debugShowCheckedModeBanner: false, 
      
      routeInformationProvider: router.routeInformationProvider,
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
      
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.blue,
      ),
    );
  }
}