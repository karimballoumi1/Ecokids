import 'package:flutter/material.dart';

class FlappyBirdLauncher extends StatelessWidget {
  const FlappyBirdLauncher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flappy Bird'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'Flappy Bird Game Coming Soon!',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
