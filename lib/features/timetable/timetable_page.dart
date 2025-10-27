import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/timetable.dart';
import '../../providers/providers.dart';

class TimetablePage extends ConsumerStatefulWidget {
  @override
  _TimetablePageState createState() => _TimetablePageState();
}

class _TimetablePageState extends ConsumerState<TimetablePage> {
  Department _selectedDepartment = Department.computerSystems;
  Year _selectedYear = Year.first;
  bool _isGridView = true;

  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  final List<String> _hours = List.generate(8, (i) => '${9 + i}:00');

  @override
  Widget build(BuildContext context) {
    final timetableAsync = ref.watch(timetableByDeptYearProvider({
      'department': _selectedDepartment,
      'year': _selectedYear,
    }));

    return Scaffold(
      appBar: AppBar(
        title: Text('Timetable'),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: timetableAsync.when(
              data: (slots) => _isGridView ? _buildGridView(slots) : _buildListView(slots),
              loading: () => Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text('Error loading timetable'),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(timetableByDeptYearProvider),
                      child: Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSlotDialog(context),
        backgroundColor: Theme.of(context).primaryColor,
        child: Icon(Icons.add),
      ).animate().scale(delay: 500.ms),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<Department>(
                  value: _selectedDepartment,
                  decoration: InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: Department.values.map((dept) {
                    return DropdownMenuItem(
                      value: dept,
                      child: Text(dept.name.replaceAllMapped(
                        RegExp(r'([A-Z])'),
                        (match) => ' ${match.group(0)}',
                      ).trim()),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedDepartment = value!),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<Year>(
                  value: _selectedYear,
                  decoration: InputDecoration(
                    labelText: 'Year',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: Year.values.map((year) {
                    return DropdownMenuItem(
                      value: year,
                      child: Text(year.name.replaceAllMapped(
                        RegExp(r'([A-Z])'),
                        (match) => ' ${match.group(0)}',
                      ).trim()),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedYear = value!),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildGridView(List<TimetableSlot> slots) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: _days.length * _hours.length,
        itemBuilder: (context, index) {
          final dayIndex = index % _days.length;
          final hourIndex = index ~/ _days.length;
          final day = _days[dayIndex];
          final hour = _hours[hourIndex];

          final slot = slots.firstWhere(
            (s) => s.dayOfWeek == (dayIndex + 1) && s.startTime.hour == (9 + hourIndex),
            orElse: () => null as TimetableSlot,
          );

          return Card(
            elevation: 4,
            child: InkWell(
              onTap: slot != null ? () => _showSlotDetails(slot) : () => _showAddSlotDialog(context, dayIndex: dayIndex, hourIndex: hourIndex),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (slot != null) ...[
                      Text(
                        slot.courseName,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Color(int.parse(slot.color.replaceFirst('#', '0xFF'))),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Text(
                        slot.room,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        slot.timeRange,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ] else ...[
                      Text(
                        hour,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Icon(
                        Icons.add,
                        size: 20,
                        color: Theme.of(context).primaryColor.withOpacity(0.5),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: index * 50));
        },
      ),
    );
  }

  Widget _buildListView(List<TimetableSlot> slots) {
    final groupedSlots = _groupSlotsByDay(slots);

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _days.length,
      itemBuilder: (context, dayIndex) {
        final day = _days[dayIndex];
        final daySlots = groupedSlots[day] ?? [];

        return Card(
          margin: EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Text(
              day,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            children: daySlots.isEmpty
                ? [
                    ListTile(
                      title: Text('No classes scheduled'),
                      trailing: IconButton(
                        icon: Icon(Icons.add),
                        onPressed: () => _showAddSlotDialog(context, dayIndex: dayIndex),
                      ),
                    ),
                  ]
                : daySlots.map((slot) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(int.parse(slot.color.replaceFirst('#', '0xFF'))),
                      child: Text(
                        slot.courseCode.substring(0, 2).toUpperCase(),
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text(slot.courseName),
                    subtitle: Text('${slot.instructor} • ${slot.room} • ${slot.timeRange}'),
                    trailing: IconButton(
                      icon: Icon(Icons.more_vert),
                      onPressed: () => _showSlotOptions(slot),
                    ),
                    onTap: () => _showSlotDetails(slot),
                  )).toList(),
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: dayIndex * 100)).slideX();
      },
    );
  }

  Map<String, List<TimetableSlot>> _groupSlotsByDay(List<TimetableSlot> slots) {
    final grouped = <String, List<TimetableSlot>>{};
    for (final slot in slots) {
      final day = _days[slot.dayOfWeek - 1];
      grouped.putIfAbsent(day, () => []).add(slot);
    }
    return grouped;
  }

  void _showSlotDetails(TimetableSlot slot) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(slot.courseName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Course Code: ${slot.courseCode}'),
            Text('Instructor: ${slot.instructor}'),
            Text('Room: ${slot.room}'),
            Text('Time: ${slot.timeRange}'),
            Text('Day: ${slot.dayName}'),
            Text('Department: ${slot.departmentName}'),
            Text('Year: ${slot.yearName}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showEditSlotDialog(slot);
            },
            child: Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _showSlotOptions(TimetableSlot slot) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.edit),
            title: Text('Edit'),
            onTap: () {
              Navigator.pop(context);
              _showEditSlotDialog(slot);
            },
          ),
          ListTile(
            leading: Icon(Icons.delete, color: Colors.red),
            title: Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _showDeleteConfirmation(slot);
            },
          ),
        ],
      ),
    );
  }

  void _showAddSlotDialog(BuildContext context, {int? dayIndex, int? hourIndex}) {
    final formKey = GlobalKey<FormState>();
    final courseNameCtl = TextEditingController();
    final courseCodeCtl = TextEditingController();
    final instructorCtl = TextEditingController();
    final roomCtl = TextEditingController();
    Department department = _selectedDepartment;
    Year year = _selectedYear;
    int dayOfWeek = (dayIndex ?? 0) + 1;
    TimeOfDay startTime = TimeOfDay(hour: hourIndex != null ? 9 + hourIndex : 9, minute: 0);
    TimeOfDay endTime = TimeOfDay(hour: hourIndex != null ? 10 + hourIndex : 10, minute: 0);
    String color = '#6366F1';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add Timetable Slot'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: courseNameCtl,
                  decoration: InputDecoration(labelText: 'Course Name'),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
                TextFormField(
                  controller: courseCodeCtl,
                  decoration: InputDecoration(labelText: 'Course Code'),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
                TextFormField(
                  controller: instructorCtl,
                  decoration: InputDecoration(labelText: 'Instructor'),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
                TextFormField(
                  controller: roomCtl,
                  decoration: InputDecoration(labelText: 'Room'),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
                DropdownButtonFormField<Department>(
                  value: department,
                  decoration: InputDecoration(labelText: 'Department'),
                  items: Department.values.map((d) => DropdownMenuItem(
                    value: d,
                    child: Text(d.name),
                  )).toList(),
                  onChanged: (v) => department = v!,
                ),
                DropdownButtonFormField<Year>(
                  value: year,
                  decoration: InputDecoration(labelText: 'Year'),
                  items: Year.values.map((y) => DropdownMenuItem(
                    value: y,
                    child: Text(y.name),
                  )).toList(),
                  onChanged: (v) => year = v!,
                ),
                DropdownButtonFormField<int>(
                  value: dayOfWeek,
                  decoration: InputDecoration(labelText: 'Day'),
                  items: List.generate(5, (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(_days[i]),
                  )),
                  onChanged: (v) => dayOfWeek = v!,
                ),
                // Time pickers would be added here for start/end time
                TextFormField(
                  initialValue: color,
                  decoration: InputDecoration(labelText: 'Color (Hex)'),
                  onChanged: (v) => color = v,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final slot = TimetableSlot(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  courseName: courseNameCtl.text,
                  courseCode: courseCodeCtl.text,
                  instructor: instructorCtl.text,
                  room: roomCtl.text,
                  department: department,
                  year: year,
                  dayOfWeek: dayOfWeek,
                  startTime: startTime,
                  endTime: endTime,
                  color: color,
                );

                final createFn = ref.read(createTimetableSlotProvider);
                await createFn(slot);
                ref.invalidate(timetableByDeptYearProvider);
                Navigator.pop(context);
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditSlotDialog(TimetableSlot slot) {
    // Similar to add dialog but pre-filled with slot data
    // Implementation would be similar to _showAddSlotDialog
  }

  void _showDeleteConfirmation(TimetableSlot slot) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Slot'),
        content: Text('Are you sure you want to delete ${slot.courseName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final deleteFn = ref.read(deleteTimetableSlotProvider);
              await deleteFn(slot.id);
              ref.invalidate(timetableByDeptYearProvider);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }
}
