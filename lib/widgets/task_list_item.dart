import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../providers/tasks_provider.dart';
import '../screens/task_form_screen.dart';

class TaskListItem extends StatelessWidget {
  final TaskModel task;
  final String searchQuery;

  const TaskListItem({
    Key? key,
    required this.task,
    required this.searchQuery,
  }) : super(key: key);

  bool _isBlocked(BuildContext context) {
    if (task.blockedById == null) return false;
    
    // Check if the blocking task is NOT done
    final allTasks = context.read<TasksProvider>().allTasks;
    try {
      final blockingTask = allTasks.firstWhere((t) => t.id == task.blockedById);
      return blockingTask.status != TaskStatus.done;
    } catch (e) {
      return false; // Blocking task doesn't exist anymore
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocked = _isBlocked(context);
    final theme = Theme.of(context);

    return Opacity(
      opacity: blocked ? 0.5 : 1.0,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: blocked ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TaskFormScreen(task: task),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: _buildHighlightedTitle(theme)),
                    _buildStatusChip(theme),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  task.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      'Due: ${DateFormat('MMM d, yyyy').format(task.dueDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: task.dueDate.isBefore(DateTime.now()) && task.status != TaskStatus.done
                            ? Colors.red
                            : Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (blocked) ...[
                      const SizedBox(width: 16),
                      const Icon(Icons.lock, size: 14, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(
                        'Blocked',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    ]
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(ThemeData theme) {
    Color bgColor;
    Color textColor;
    switch (task.status) {
      case TaskStatus.todo:
        bgColor = Colors.grey.shade200;
        textColor = Colors.grey.shade800;
        break;
      case TaskStatus.inProgress:
        bgColor = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
        break;
      case TaskStatus.done:
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        task.status.name.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildHighlightedTitle(ThemeData theme) {
    if (searchQuery.isEmpty) {
      return Text(
        task.title,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      );
    }

    final lowerTitle = task.title.toLowerCase();
    final lowerQuery = searchQuery.toLowerCase();
    
    if (!lowerTitle.contains(lowerQuery)) {
      return Text(
        task.title,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      );
    }

    final startIndex = lowerTitle.indexOf(lowerQuery);
    final endIndex = startIndex + lowerQuery.length;

    return RichText(
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        children: [
          TextSpan(text: task.title.substring(0, startIndex)),
          TextSpan(
            text: task.title.substring(startIndex, endIndex),
            style: const TextStyle(backgroundColor: Colors.yellow, color: Colors.black),
          ),
          TextSpan(text: task.title.substring(endIndex)),
        ],
      ),
    );
  }
}
