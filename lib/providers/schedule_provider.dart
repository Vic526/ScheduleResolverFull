import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'package:uuid/uuid.dart';


class SchedulerProvider extends ChangeNotifier {
  final List<TaskModel> _tasks = [];
  final Uuid _uuid = const Uuid();

  List<TaskModel> get tasks => _tasks;

  List<String> get conflicts {
    List<String> conflictMessages = [];
    for (int i = 0; i < _tasks.length; i++) {
      for (int j = i + 1; j < _tasks.length; j++) {
        if (_hasTimeConflict(_tasks[i], _tasks[j])) {
          conflictMessages.add(
            'Conflict: "${_tasks[i].title}" overlaps with "${_tasks[j].title}"'
          );
        }
      }
    }
    return conflictMessages;
  }

  bool _hasTimeConflict(TaskModel task1, TaskModel task2) {
    if (task1.date != task2.date) return false;
    
    final start1 = task1.startTime.hour * 60 + task1.startTime.minute;
    final end1 = task1.endTime.hour * 60 + task1.endTime.minute;
    final start2 = task2.startTime.hour * 60 + task2.startTime.minute;
    final end2 = task2.endTime.hour * 60 + task2.endTime.minute;
    
    return start1 < end2 && end1 > start2;
  }

  void addTask({

    required String title,
    required String category,
    required DateTime date,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required int urgency,
    required int importance,
    required double estimatedEffortHours,
    required String energyLevel,


}) {
    final newTask = TaskModel(
        id: _uuid.v4() ,
        title: title,
        category: category,
        date: date,
        startTime: startTime,
        endTime: endTime,
        urgency: urgency,
        importance: importance,
        estimatedEffortHours: estimatedEffortHours,
        energyLevel: energyLevel,
    );
    _tasks.add(newTask);
    notifyListeners();
  }


  void removeTask(String id) {

    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }
}