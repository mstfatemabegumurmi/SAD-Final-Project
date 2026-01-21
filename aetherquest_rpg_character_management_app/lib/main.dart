import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aetherquest_rpg_character_management_app/core/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://osidfqqybwzjagmlztio.supabase.co',
    anonKey: 'sb_publishable_szb1nltEAcj9H2rhK_9RqQ_WFuLU3TV',
  );

  runApp(const AetherQuestApp());
}

class AetherQuestApp extends StatelessWidget {
  const AetherQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AetherQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const AuthGate(),
    );
  }
}
