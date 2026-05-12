import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/app_provider.dart';
import '../widgets/task_list_screen.dart';
import 'focus_timer_screen.dart';

class OfficeScreen extends StatefulWidget {
  const OfficeScreen({super.key});
  @override
  State<OfficeScreen> createState() => _OfficeScreenState();
}

class _OfficeScreenState extends State<OfficeScreen> {
  final _taskCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  String _priority = 'mid';

  void _addTask(AppProvider p) {
    if (_taskCtrl.text.trim().isEmpty) return;
    p.addTask(_taskCtrl.text.trim(), SessionType.office,
        priority: _priority, deadline: _timeCtrl.text.trim());
    _taskCtrl.clear(); _timeCtrl.clear();
    setState(() => _priority = 'mid');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    return TaskListScreen(
      title: 'Office Session',
      timeRange: '10:00 AM – 6:00 PM',
      session: SessionType.office,
      themeColor: const Color(0xFF2563EB),
      lightColor: const Color(0xFFEFF6FF),
      headerIcon: Icons.work,
      extraBottom: Column(children: [
        // Add task form
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outline.withOpacity(0.2)),
          ),
          child: Column(children: [
            TextField(
              controller: _taskCtrl,
              decoration: InputDecoration(
                hintText: 'Add a task...',
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _priority,
                  isDense: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'high', child: Text('High')),
                    DropdownMenuItem(value: 'mid', child: Text('Medium')),
                    DropdownMenuItem(value: 'low', child: Text('Low')),
                  ],
                  onChanged: (v) => setState(() => _priority = v!),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _timeCtrl,
                  decoration: InputDecoration(
                    hintText: 'Deadline',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _addTask(p),
                icon: const Icon(Icons.add),
                label: const Text('Add task'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const FocusTimerScreen())),
          icon: const Icon(Icons.timer),
          label: const Text('Open focus timer'),
        ),
      ]),
    );
  }
}
