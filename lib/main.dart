import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ucogahizsunktuuhkcnb.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVjb2dhaGl6c3Vua3R1dWhrY25iIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM1NjcxNzksImV4cCI6MjA3OTE0MzE3OX0.APRODxJUgeBCHSQYGsDnP3nR66UR2bOt2w1R2MGYMcs',
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MON FRENCH',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Color(0xFFF5F5F5),
      ),
      home: AuthScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}