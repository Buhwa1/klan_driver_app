import 'package:flutter/material.dart';

class KlanDriverApp extends StatelessWidget {
  const KlanDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Klan Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Klan Driver App'),
        ),
      ),
    );
  }
}
