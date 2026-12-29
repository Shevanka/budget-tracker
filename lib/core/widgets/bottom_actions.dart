import 'package:flutter/material.dart';

/// Full-width buttons pinned to the bottom of a screen. Pass it as the
/// scaffold's bottomNavigationBar.
class BottomActions extends StatelessWidget {
  const BottomActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the main action reachable while the keyboard is open.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Primary button that shows progress while [isBusy].
class BusyFilledButton extends StatelessWidget {
  const BusyFilledButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    this.busyLabel = 'Menyimpan',
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;
  final String busyLabel;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isBusy ? null : onPressed,
      child: isBusy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                semanticsLabel: busyLabel,
              ),
            )
          : Text(label),
    );
  }
}
