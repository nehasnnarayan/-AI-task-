import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/database_service.dart';

class TasksProvider with ChangeNotifier {
  final DatabaseService _dbService;
  
  List<TaskModel> _allTasks = [];
  List<TaskModel> _filteredTasks = [];
  
  bool _isLoading = false;
  
  // Filtering & Search
  String _searchQuery = '';
  TaskStatus? _filterStatus;
  Timer? _debounceTimer;

  TasksProvider(this._dbService) {
    _loadTasks();
  }

  List<TaskModel> get tasks => _filteredTasks;
  List<TaskModel> get allTasks => _allTasks; // for dropdowns (e.g. blockedBy)
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  TaskStatus? get filterStatus => _filterStatus;

  Future<void> _loadTasks() async {
    _allTasks = _dbService.getAllTasks();
    _applyFilters();
  }

  void _applyFilters() {
    _filteredTasks = _allTasks.where((task) {
      final matchesStatus = _filterStatus == null || task.status == _filterStatus;
      final matchesSearch = _searchQuery.isEmpty || 
          task.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void setFilterStatus(TaskStatus? status) {
    _filterStatus = status;
    _applyFilters();
  }

  Future<void> addTask(TaskModel task) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2)); // Simulated delay
    
    await _dbService.saveTask(task);
    _allTasks.add(task);
    _applyFilters();
    
    _setLoading(false);
  }

  Future<void> updateTask(TaskModel updatedTask) async {
    _setLoading(true);
    await Future.delayed(const Duration(seconds: 2)); // Simulated delay
    
    await _dbService.saveTask(updatedTask);
    final index = _allTasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _allTasks[index] = updatedTask;
    }
    _applyFilters();
    
    _setLoading(false);
  }

  Future<void> deleteTask(String id) async {
    await _dbService.deleteTask(id);
    _allTasks.removeWhere((t) => t.id == id);
    // If any tasks are blocked by this task, we might want to unblock them, but 
    // for now we'll just leave it as is or clear blockedById
    for (var i = 0; i < _allTasks.length; i++) {
      if (_allTasks[i].blockedById == id) {
        final updated = _allTasks[i].copyWith(blockedById: null);
        await _dbService.saveTask(updated);
        _allTasks[i] = updated;
      }
    }
    _applyFilters();
  }
  
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
