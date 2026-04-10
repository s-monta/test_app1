import 'package:flutter/material.dart';

class PressCountMessage extends StatelessWidget {
  const PressCountMessage({
    super.key,
    required this.pressCount,
  });

  final int pressCount;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '共有カウンター: $pressCount回',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
