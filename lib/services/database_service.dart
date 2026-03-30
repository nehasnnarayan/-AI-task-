import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class DatabaseService {
  static const String tasksBoxName = 'tasksBox';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskStatusAdapter());
    Hive.registerAdapter(TaskModelAdapter());
    await Hive.openBox<TaskModel>(tasksBoxName);
  }

  Box<TaskModel> get _tasksBox => Hive.box<TaskModel>(tasksBoxName);

  List<TaskModel> getAllTasks() {
    return _tasksBox.values.toList();
  }

  Future<void> saveTask(TaskModel task) async {
    await _tasksBox.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }
  
  Future<void> clearAll() async {
    await _tasksBox.clear();
  }
}
