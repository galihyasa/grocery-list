import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

Future<bool> confirm(
  BuildContext context,
  String title,
  String body,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          action == 'Hapus'
              ? Icons.delete_outline_rounded
              : Icons.logout_rounded,
          color: AppColors.red,
          size: 34,
        ),
        title: Text(title),
        content: Text(body, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
