import 'package:flutter/material.dart';

class SleepPage extends StatelessWidget {
  const SleepPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Uyku Takibi')),
      body: const Center(
        child: Text('Uyku kayıtları ve grafikler burada olacak.'),
      ),
    );
  }
}
