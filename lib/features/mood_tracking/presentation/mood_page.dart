import 'package:flutter/material.dart';

class MoodPage extends StatelessWidget {
  const MoodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ruh Hali Takibi')),
      body: const Center(
        child: Text('Ruh hali kayıtları ve analizler burada olacak.'),
      ),
    );
  }
}
