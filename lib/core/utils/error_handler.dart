import 'package:flutter/material.dart';
import 'package:eagle_crm/core/error/failures.dart';

class ErrorHandler {
  static void showError(BuildContext context, Failure failure) {
    String title = 'Error';
    
    if (failure is ServerFailure) {
      title = 'Server Error';
    } else if (failure is NetworkFailure) {
      title = 'Connection Error';
    } else if (failure is AuthenticationFailure) {
      title = 'Authentication Error';
    } else if (failure is UnauthorizedFailure) {
      title = 'Unauthorized';
    } else if (failure is ValidationFailure) {
      title = 'Validation Error';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(failure.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  static void showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
