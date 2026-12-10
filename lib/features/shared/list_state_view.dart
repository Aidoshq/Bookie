import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';

class ListStateView extends StatelessWidget {
  final bool loading, empty;
  final ApiException? error;
  final VoidCallback retry, emptyAction;
  final String emptyMessage, emptyLabel;
  final Widget child;
  const ListStateView({
    super.key,
    required this.loading,
    required this.empty,
    required this.error,
    required this.retry,
    required this.emptyAction,
    required this.emptyMessage,
    required this.emptyLabel,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final failure = error;
    if (failure != null) {
      return _message(errorText(failure), 'Retry', retry, Icons.cloud_off);
    }
    if (empty) {
      return _message(
        emptyMessage,
        emptyLabel,
        emptyAction,
        Icons.auto_stories_outlined,
      );
    }
    return child;
  }

  Widget _message(
    String message,
    String label,
    VoidCallback action,
    IconData icon,
  ) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: action, child: Text(label)),
        ],
      ),
    ),
  );
}
