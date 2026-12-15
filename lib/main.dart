import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/laporan_page.dart';
import 'providers/laporan_provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => LaporanProvider(),
    child: const MyApp(),
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Laporan Foto + Lokasi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LaporanPage(),
    );
  }
}
