import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SchoolBellApp());
}

class SchoolBellApp extends StatelessWidget {
  const SchoolBellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'جرس المدرسة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        fontFamily: 'Roboto', // يمكن استبداله بخط عربي
      ),
      home: const HomeScreen(),
    );
  }
}