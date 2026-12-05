import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/firestore_finance_repository.dart';
import 'data/repositories/shared_preferences_user_preferences_repository.dart';
import 'firebase_options.dart';
import 'pantallas/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = FirebaseAuthRepository();
    final financeRepository = FirestoreFinanceRepository();
    final preferencesRepository = SharedPreferencesUserPreferencesRepository();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(
        repository: repository,
        financeRepository: financeRepository,
        preferencesRepository: preferencesRepository,
      ),
    );
  }
}
