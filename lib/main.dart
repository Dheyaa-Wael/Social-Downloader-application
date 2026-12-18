import 'package:flutter/material.dart';
import 'homepage.dart';
import 'package:flutter/services.dart';

const channel = MethodChannel('downloader_bridge');

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Social Downloader',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}