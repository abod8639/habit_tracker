import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Fallback full-screen widget rendered when a fatal app initialization or root error occurs.
/// In release mode, technical diagnostics are hidden from end users to avoid information leakage.
class ErrorApp extends StatelessWidget {
  final String error;
  final VoidCallback? onRestart;

  const ErrorApp({
    super.key,
    this.error = 'Failed to initialize app',
    this.onRestart,
  });

  String get _displayError {
    if (kReleaseMode) {
      return 'An unexpected initialization error occurred. Please restart the app.';
    }
    return error.isNotEmpty ? error : 'Failed to initialize app';
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'An error occurred',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _displayError,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onRestart,
                  child: const Text('Restart'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
