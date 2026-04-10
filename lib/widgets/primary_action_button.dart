import 'package:flutter/material.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    this.label,
    this.child,
    required this.onPressed,
  }) : assert(label != null || child != null);

  final String? label;
  final Widget? child;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: child ?? Text(label!),
    );
  }
}
