import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../services/ai_schedule_service.dart';
import '../models/task_model.dart';
import 'task_input_screen.dart';
import 'recommendation_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<SchedulerProvider>(context);
    final aiService = Provider.of<AiScheduleService>(context);

    final sortedTasks = List<TaskModel>.from(scheduleProvider.tasks);
    sortedTasks.sort((a, b) => a.startTime.hour.compareTo(b.startTime.hour));

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Resolver'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (scheduleProvider.conflicts.isNotEmpty)
              Card(
                color: Colors.red.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(
                            'Schedule Conflicts Detected',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...scheduleProvider.conflicts.map((conflict) => Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Text('• $conflict'),
                      )),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (aiService.errorMessage != null)
              Card(
                color: Colors.orange.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Error: ${aiService.errorMessage}')),
                    ],
                  ),
                ),
              ),
            if (aiService.currentAnalysis != null)
              Card(
                color: Colors.green.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('🎉 Recommendation Ready!', style: TextStyle(fontWeight: FontWeight.bold)),
                      ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecommendationScreen())), child: const Text('View Recommendations'))
                    ]
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: sortedTasks.isEmpty
                  ? const Center(child: Text('No tasks added yet!'))
                  : ListView.builder(
                      itemCount: sortedTasks.length,
                      itemBuilder: (context, index) {
                        final task = sortedTasks[index];
                        return Card(
                          child: ListTile(
                            title: Text(task.title),
                            subtitle: Text('${task.category} | ${task.startTime.hourOfPeriod}:${task.startTime.minute.toString().padLeft(2, '0')} ${task.startTime.period == DayPeriod.am ? 'AM' : 'PM'} - ${task.endTime.hourOfPeriod}:${task.endTime.minute.toString().padLeft(2, '0')} ${task.endTime.period == DayPeriod.am ? 'AM' : 'PM'}'),
                            trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => scheduleProvider.removeTask(task.id)),
                          ),
                        );
                      },
                    ),
            ),
            if (sortedTasks.isNotEmpty)
              ElevatedButton(
                onPressed: aiService.isLoading ? null : () => aiService.analyzeSchedule(scheduleProvider.tasks),
                child: aiService.isLoading ? const CircularProgressIndicator() : const Text('Resolve Conflicts With AI'),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaskInputScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}