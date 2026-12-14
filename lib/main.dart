import 'package:flutter/material.dart';

import 'screens/catalog_page.dart';

void main() => runApp(const PustakaBukuApp());

class PustakaBukuApp extends StatelessWidget {
  const PustakaBukuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pustaka Buku',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const CatalogPage(),
    );
  }
}