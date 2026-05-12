import 'package:flutter/material.dart';
import 'dart:async';
import '../models/task_model.dart';
import '../widgets/task_list_screen.dart';

class EveningScreen extends StatefulWidget {
  const EveningScreen({super.key});
  @override
  State<EveningScreen> createState() => _EveningScreenState();
}

class _EveningScreenState extends State<EveningScreen> {
  late Timer _timer;
  String _countdown = '';

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _updateCountdown());
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final target = DateTime(now.year, now.month, now.day, 23, 0);
    var diff = target.difference(now);
    if (diff.isNegative) diff = Duration.zero;
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    setState(() => _countdown = '${h}h ${m}m');
  }

  @override
  void dispose() { _timer.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return TaskListScreen(
      title: 'Evening Wind-Down',
      timeRange: '6:00 PM – 11:00 PM',
      session: SessionType.evening,
      themeColor: const Color(0xFF7C3AED),
      lightColor: const Color(0xFFF5F3FF),
      headerIcon: Icons.nights_stay,
      extraBottom: Column(children: [
        // Sleep countdown
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF5F3FF), Color(0xFFEDE9FE)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDD6FE)),
          ),
          child: Column(children: [
            Text(_countdown,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600,
                    color: Color(0xFF5B21B6))),
            const Text('until target sleep time (11:00 PM)',
                style: TextStyle(fontSize: 12, color: Color(0xFF7C3AED))),
          ]),
        ),
        const SizedBox(height: 12),

        // Reflection
        const _ReflectionCard('What went well today?', Icons.thumb_up_outlined),
        const SizedBox(height: 8),
        const _ReflectionCard('What distracted me?', Icons.remove_circle_outline),
        const SizedBox(height: 8),
        const _ReflectionCard('What should improve tomorrow?', Icons.trending_up),
      ]),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  final String question;
  final IconData icon;
  const _ReflectionCard(this.question, this.icon);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 16, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 6),
          Text(question, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ]),
        const SizedBox(height: 8),
        TextField(
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'Write something...',
            hintStyle: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.4)),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.all(10),
          ),
          style: const TextStyle(fontSize: 13),
        ),
      ]),
    );
  }
}
