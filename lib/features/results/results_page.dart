import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/result.dart';
import '../../providers/providers.dart';

class ResultsPage extends ConsumerStatefulWidget {
  const ResultsPage({super.key});

  @override
  ConsumerState<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends ConsumerState<ResultsPage> {
  final _formKey = GlobalKey<FormState>();
  final _courseCodeController = TextEditingController();
  final _courseNameController = TextEditingController();
  final _gradeController = TextEditingController();
  final _semesterController = TextEditingController();
  final _yearController = TextEditingController();

  String _selectedGrade = 'A';
  String _selectedSemester = 'Fall';
  int _selectedYear = DateTime.now().year;

  @override
  void dispose() {
    _courseCodeController.dispose();
    _courseNameController.dispose();
    _gradeController.dispose();
    _semesterController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _showAddResultDialog() {
    _courseCodeController.clear();
    _courseNameController.clear();
    _gradeController.clear();
    _semesterController.clear();
    _yearController.clear();
    _selectedGrade = 'A';
    _selectedSemester = 'Fall';
    _selectedYear = DateTime.now().year;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Result'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _courseCodeController,
                  decoration: const InputDecoration(labelText: 'Course Code'),
                  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                ),
                TextFormField(
                  controller: _courseNameController,
                  decoration: const InputDecoration(labelText: 'Course Name'),
                  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                ),
                DropdownButtonFormField<String>(
                  value: _selectedGrade,
                  decoration: const InputDecoration(labelText: 'Grade'),
                  items: ['A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D', 'F']
                      .map((grade) => DropdownMenuItem(value: grade, child: Text(grade)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedGrade = value!),
                ),
                DropdownButtonFormField<String>(
                  value: _selectedSemester,
                  decoration: const InputDecoration(labelText: 'Semester'),
                  items: ['Fall', 'Spring', 'Summer']
                      .map((semester) => DropdownMenuItem(value: semester, child: Text(semester)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedSemester = value!),
                ),
                TextFormField(
                  controller: _yearController,
                  decoration: const InputDecoration(labelText: 'Year'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Required';
                    final year = int.tryParse(value!);
                    if (year == null || year < 2000 || year > 2030) return 'Invalid year';
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _addResult,
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addResult() async {
    if (!_formKey.currentState!.validate()) return;

    final year = int.parse(_yearController.text);
    final createResult = ref.read(createResultProvider);

    try {
      await createResult(
        'student123', // TODO: Get from auth
        _courseCodeController.text,
        _courseNameController.text,
        _selectedGrade,
        _selectedSemester,
        year,
      );
      Navigator.of(context).pop();
      ref.invalidate(resultsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result added successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _deleteResult(String id) async {
    final deleteResult = ref.read(deleteResultProvider);
    try {
      await deleteResult(id);
      ref.invalidate(resultsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(resultsProvider);
    final gpaAsync = ref.watch(overallGPAProvider('student123'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddResultDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // GPA Summary Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  gpaAsync.when(
                    data: (gpa) => Column(
                      children: [
                        Text(
                          gpa.toStringAsFixed(2),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Overall GPA'),
                      ],
                    ),
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => const Text('Error'),
                  ),
                  resultsAsync.when(
                    data: (results) => Column(
                      children: [
                        Text(
                          results.length.toString(),
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Total Courses'),
                      ],
                    ),
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => const Text('Error'),
                  ),
                ],
              ),
            ),
          ),

          // Results List
          Expanded(
            child: resultsAsync.when(
              data: (results) {
                if (results.isEmpty) {
                  return const Center(
                    child: Text('No results yet. Add your first result!'),
                  );
                }

                // Group by semester
                final groupedResults = <String, List<Result>>{};
                for (var result in results) {
                  final key = '${result.semester} ${result.year}';
                  groupedResults.putIfAbsent(key, () => []).add(result);
                }

                return ListView.builder(
                  itemCount: groupedResults.length,
                  itemBuilder: (context, index) {
                    final semesterKey = groupedResults.keys.elementAt(index);
                    final semesterResults = groupedResults[semesterKey]!;

                    final semesterGPA = semesterResults.isEmpty
                        ? 0.0
                        : semesterResults.map((r) => r.gpa).reduce((a, b) => a + b) / semesterResults.length;

                    return ExpansionTile(
                      title: Text(semesterKey),
                      subtitle: Text('GPA: ${semesterGPA.toStringAsFixed(2)} • ${semesterResults.length} courses'),
                      children: semesterResults.map((result) => ListTile(
                        title: Text('${result.courseCode}: ${result.courseName}'),
                        subtitle: Text(result.gradePointDisplay),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteResult(result.id),
                        ),
                      )).toList(),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
