import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../models/task_model.dart';
import '../providers/tasks_provider.dart';

// Global singleton to hold draft state across the app session
class FormDraft {
  static String title = '';
  static String description = '';
  static DateTime? dueDate;
  static TaskStatus status = TaskStatus.todo;
  static String? blockedById;

  static void clear() {
    title = '';
    description = '';
    dueDate = null;
    status = TaskStatus.todo;
    blockedById = null;
  }
}

class TaskFormScreen extends StatefulWidget {
  final TaskModel? task; // If null, user is creating a task

  const TaskFormScreen({Key? key, this.task}) : super(key: key);

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  DateTime? _dueDate;
  TaskStatus _status = TaskStatus.todo;
  String? _blockedById; // ID of the task that blocks this one

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      // Edit mode
      _titleController = TextEditingController(text: widget.task!.title);
      _descriptionController = TextEditingController(text: widget.task!.description);
      _dueDate = widget.task!.dueDate;
      _status = widget.task!.status;
      _blockedById = widget.task!.blockedById;
    } else {
      // Create mode - load draft if available
      _titleController = TextEditingController(text: FormDraft.title);
      _descriptionController = TextEditingController(text: FormDraft.description);
      _dueDate = FormDraft.dueDate;
      _status = FormDraft.status;
      _blockedById = FormDraft.blockedById;
    }

    _titleController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (widget.task == null) {
      // Save to draft only in create mode
      FormDraft.title = _titleController.text;
      FormDraft.description = _descriptionController.text;
      FormDraft.dueDate = _dueDate;
      FormDraft.status = _status;
      FormDraft.blockedById = _blockedById;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
        _onFieldChanged();
      });
    }
  }

  void _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date')),
      );
      return;
    }

    final provider = context.read<TasksProvider>();
    
    final newTask = TaskModel(
      id: widget.task?.id ?? const Uuid().v4(),
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _dueDate!,
      status: _status,
      blockedById: _blockedById,
    );

    if (widget.task == null) {
      await provider.addTask(newTask);
      FormDraft.clear();
    } else {
      await provider.updateTask(newTask);
    }
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;
    final provider = context.watch<TasksProvider>();
    final isLoading = provider.isLoading;
    final allTasks = provider.allTasks.where((t) => t.id != widget.task?.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: isLoading ? null : () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (C) => AlertDialog(
                    title: const Text('Delete Task'),
                    content: const Text('Are you sure you want to delete this task?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(C, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(C, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await provider.deleteTask(widget.task!.id);
                  if (mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: isLoading,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v!.isEmpty ? 'Title cannot be empty' : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  validator: (v) => v!.isEmpty ? 'Description cannot be empty' : null,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _dueDate == null
                              ? 'Select Date'
                              : DateFormat('MMM d, yyyy').format(_dueDate!),
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TaskStatus>(
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  value: _status,
                  items: TaskStatus.values.map((s) {
                    return DropdownMenuItem(value: s, child: Text(s.name.toUpperCase()));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _status = val!;
                      _onFieldChanged();
                    });
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  decoration: const InputDecoration(
                    labelText: 'Blocked By (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  value: _blockedById,
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('None'),
                    ),
                    ...allTasks.map((t) {
                      return DropdownMenuItem(
                        value: t.id,
                        child: Text(t.title),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _blockedById = val;
                      _onFieldChanged();
                    });
                  },
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _saveTask,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            'Save Task',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
