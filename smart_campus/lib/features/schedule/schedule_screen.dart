import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../models/schedule_model.dart';
import '../../services/schedule_provider.dart';
import '../../widgets/app_card.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _selectedDay = Helpers.getCurrentDayIndex();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ScheduleProvider>();
    final daySchedules = provider.getSchedulesForDay(_selectedDay);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Day selector
          Container(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: List.generate(7, (i) {
                final isSelected = _selectedDay == i;
                final isToday = Helpers.getCurrentDayIndex() == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDay = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF2563EB)
                            : isToday
                                ? const Color(0xFF2563EB).withOpacity(0.1)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            AppConstants.weekDaysShort[i].substring(0, 1),
                            style: TextStyle(
                              fontSize: 11,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppConstants.weekDaysShort[i].substring(1, 2),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : isDark
                                      ? const Color(0xFFF1F5F9)
                                      : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Schedule list
          Expanded(
            child: daySchedules.isEmpty
                ? _EmptySchedule(
                    onAdd: () => _showAddDialog(context))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: daySchedules.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ScheduleTile(
                        schedule: daySchedules[i],
                        onEdit: () =>
                            _showAddDialog(context, existing: daySchedules[i]),
                        onDelete: () => _confirmDelete(context, daySchedules[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ScheduleModel s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Remove "${s.subject}" from your schedule?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              context.read<ScheduleProvider>().deleteSchedule(s.id);
              Navigator.pop(context);
            },
            child: const Text('Delete',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, {ScheduleModel? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddScheduleSheet(
        existing: existing,
        defaultDay: _selectedDay,
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  final ScheduleModel schedule;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ScheduleTile(
      {required this.schedule, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color = Color(AppConstants.subjectColors[
        schedule.colorIndex % AppConstants.subjectColors.length]);
    final isOngoing =
        Helpers.isClassOngoing(schedule.startTime, schedule.endTime);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isOngoing ? Border.all(color: color, width: 2) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.book_rounded, color: color, size: 22),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(schedule.subject,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            if (isOngoing)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Now',
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(schedule.instructor,
                style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 13, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text('${schedule.startTime} - ${schedule.endTime}',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF94A3B8))),
                const SizedBox(width: 10),
                const Icon(Icons.room_outlined,
                    size: 13, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(schedule.room,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF94A3B8))),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert_rounded, size: 20),
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(
                value: 'delete',
                child: Text('Delete',
                    style: TextStyle(color: Color(0xFFEF4444)))),
          ],
          onSelected: (v) {
            if (v == 'edit') onEdit();
            if (v == 'delete') onDelete();
          },
        ),
      ),
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptySchedule({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📅', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('No classes this day',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Tap + to add a class',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Class'),
          ),
        ],
      ),
    );
  }
}

// ── Add/Edit Sheet ────────────────────────────────────────────────────────────

class _AddScheduleSheet extends StatefulWidget {
  final ScheduleModel? existing;
  final int defaultDay;

  const _AddScheduleSheet({this.existing, required this.defaultDay});

  @override
  State<_AddScheduleSheet> createState() => _AddScheduleSheetState();
}

class _AddScheduleSheetState extends State<_AddScheduleSheet> {
  final _subjectCtrl = TextEditingController();
  final _instructorCtrl = TextEditingController();
  final _roomCtrl = TextEditingController();
  late int _selectedDay;
  late int _colorIndex;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 30);

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.defaultDay;
    _colorIndex = 0;
    if (widget.existing != null) {
      final e = widget.existing!;
      _subjectCtrl.text = e.subject;
      _instructorCtrl.text = e.instructor;
      _roomCtrl.text = e.room;
      _selectedDay = e.dayIndex;
      _colorIndex = e.colorIndex;
    }
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _instructorCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              widget.existing == null ? 'Add Class' : 'Edit Class',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),

            _field('Subject', _subjectCtrl, 'e.g. Mathematics'),
            const SizedBox(height: 12),
            _field('Instructor', _instructorCtrl, 'e.g. Dr. Ahmed'),
            const SizedBox(height: 12),
            _field('Room', _roomCtrl, 'e.g. Room 101'),
            const SizedBox(height: 16),

            // Day selector
            Text('Day', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(7, (i) {
                  final sel = _selectedDay == i;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF2563EB)
                            : isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        AppConstants.weekDaysShort[i],
                        style: TextStyle(
                          color: sel ? Colors.white : null,
                          fontWeight: sel ? FontWeight.w600 : null,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            // Time pickers
            Row(
              children: [
                Expanded(
                  child: _TimePicker(
                    label: 'Start Time',
                    time: _startTime,
                    onPick: (t) => setState(() => _startTime = t),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimePicker(
                    label: 'End Time',
                    time: _endTime,
                    onPick: (t) => setState(() => _endTime = t),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Color picker
            Text('Color', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                AppConstants.subjectColors.length,
                (i) => GestureDetector(
                  onTap: () => setState(() => _colorIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(AppConstants.subjectColors[i]),
                      shape: BoxShape.circle,
                      border: _colorIndex == i
                          ? Border.all(
                              color: Colors.white, width: 3)
                          : null,
                      boxShadow: _colorIndex == i
                          ? [
                              BoxShadow(
                                color: Color(AppConstants.subjectColors[i])
                                    .withOpacity(0.5),
                                blurRadius: 8,
                              )
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(widget.existing == null ? 'Add Class' : 'Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontSize: 14)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  void _save() {
    if (_subjectCtrl.text.trim().isEmpty) return;

    final schedule = ScheduleModel(
      id: widget.existing?.id ?? const Uuid().v4(),
      subject: _subjectCtrl.text.trim(),
      instructor: _instructorCtrl.text.trim(),
      room: _roomCtrl.text.trim(),
      startTime: Helpers.formatTime(_startTime),
      endTime: Helpers.formatTime(_endTime),
      dayIndex: _selectedDay,
      colorIndex: _colorIndex,
    );

    final provider = context.read<ScheduleProvider>();
    if (widget.existing == null) {
      provider.addSchedule(schedule);
    } else {
      provider.updateSchedule(schedule);
    }
    Navigator.pop(context);
  }
}

class _TimePicker extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onPick;

  const _TimePicker(
      {required this.label, required this.time, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontSize: 14)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            final picked = await showTimePicker(
                context: context, initialTime: time);
            if (picked != null) onPick(picked);
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 18, color: Color(0xFF94A3B8)),
                const SizedBox(width: 8),
                Text(Helpers.formatTime(time),
                    style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
