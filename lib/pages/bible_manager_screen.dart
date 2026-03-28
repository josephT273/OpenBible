import 'package:flutter/material.dart';

class BibleManagerScreen extends StatefulWidget {
  const BibleManagerScreen({super.key});

  @override
  State<BibleManagerScreen> createState() => _BibleManagerScreenState();
}

class _BibleManagerScreenState extends State<BibleManagerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bible Manager")),
      body: Center(child: Text("Coming Soon")),
    );
  }
}
