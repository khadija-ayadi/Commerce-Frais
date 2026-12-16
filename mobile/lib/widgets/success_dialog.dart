import "dart:async";
import "package:flutter/material.dart";
import "package:lottie/lottie.dart";
import "../utils/context_ext.dart";

/// Small confirmation popup with a Lottie animation, closes by itself.
Future<void> showSuccessDialog(BuildContext context, String message) {
  return showDialog<void>(
    context: context,
    builder: (_) => _SuccessDialog(message: message),
  );
}

class _SuccessDialog extends StatefulWidget {
  final String message;
  const _SuccessDialog({required this.message});

  @override
  State<_SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<_SuccessDialog> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Lottie.asset(
              "assets/lottie/success.json",
              repeat: false,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.check_circle, size: 80, color: context.cs.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}