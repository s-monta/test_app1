import 'package:flutter/material.dart';

import '../widgets/press_count_message.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/welcome_message.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pressCount = 0;

  void _incrementCount() {
    setState(() {
      _pressCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const WelcomeMessage(),
                const SizedBox(height: 24),
                PrimaryActionButton(
                  label: '収入を記録',
                  onPressed: _incrementCount,
                ),
                const SizedBox(height: 12),
                PrimaryActionButton(
                  label: '支出を記録',
                  onPressed: _incrementCount,
                ),
                const SizedBox(height: 24),
                PressCountMessage(pressCount: _pressCount),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
