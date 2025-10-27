import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/assignment.dart';

class AssignmentsPage extends ConsumerWidget {
  const AssignmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignmentsAsync = ref.watch(assignmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignments'),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        child: assignmentsAsync.when(
          data: (items) {
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 64,
                      color: Theme.of(context).primaryColor.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No assignments yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add one using the + button',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ).animate().fadeIn(),
              );
            }
            return ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) {
                final a = items[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Checkbox(
                      value: a.completed,
                      onChanged: (value) async {
                        final updated = Assignment(
                          id: a.id,
                          title: a.title,
                          course: a.course,
                          dueDate: a.dueDate,
                          completed: value ?? false,
                        );
                        await ref.read(updateAssignmentProvider)(updated);
                        ref.invalidate(assignmentsProvider);
                      },
                    ),
                    title: Text(
                      a.title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: a.completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.course,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          'Due: ${a.dueDate.toLocal().toString().split(' ')[0]}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: a.dueDate.isBefore(DateTime.now()) && !a.completed
                                ? Colors.red
                                : Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await ref.read(deleteAssignmentProvider)(a.id);
                        ref.invalidate(assignmentsProvider);
                      },
                    ),
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: i * 100)).slideX();
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text('Error loading assignments'),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
      ).animate().scale(delay: 500.ms),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final titleCtl = TextEditingController();
    final courseCtl = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New Assignment'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: courseCtl,
                decoration: const InputDecoration(labelText: 'Course'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Due Date: ${selectedDate.toLocal().toString().split(' ')[0]}'),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setState(() => selectedDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final fn = ref.read(createAssignmentProvider);
                await fn(titleCtl.text, courseCtl.text, selectedDate);
                Navigator.pop(context);
                ref.invalidate(assignmentsProvider);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
