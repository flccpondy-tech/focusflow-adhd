import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/task_model.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    final mp = p.getSessionProgress(SessionType.morning);
    final op = p.getSessionProgress(SessionType.office);
    final ep = p.getSessionProgress(SessionType.evening);
    final overall = (mp + op + ep) / 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Statistics', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Top stats grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              _StatCard('${p.streak}', 'Day streak', '🔥', const Color(0xFFF97316)),
              _StatCard('${p.xp}', 'Total XP', '⭐', const Color(0xFF2563EB)),
              _StatCard('${p.totalDoneToday}', 'Tasks done', '✅', const Color(0xFF10B981)),
              _StatCard('${(overall * 100).round()}%', "Today's score", '📊', const Color(0xFF7C3AED)),
            ],
          ),

          const SizedBox(height: 24),
          const Text('Session breakdown',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          _SessionBar('Morning', '🌅', mp, const Color(0xFFF97316)),
          const SizedBox(height: 10),
          _SessionBar('Office', '💼', op, const Color(0xFF2563EB)),
          const SizedBox(height: 10),
          _SessionBar('Evening', '🌙', ep, const Color(0xFF7C3AED)),

          const SizedBox(height: 24),
          const Text('How are you feeling today?',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['😊', '😐', '😔', '😤', '🤯'].map((mood) {
              final selected = p.todayMood == mood;
              return GestureDetector(
                onTap: () => p.logMood(mood),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected ? cs.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? cs.primary : cs.outline.withOpacity(0.2),
                    ),
                  ),
                  child: Text(mood, style: const TextStyle(fontSize: 28)),
                ),
              );
            }).toList(),
          ),

          if (p.todayMood.isNotEmpty) ...[
            const SizedBox(height: 10),
            Center(
              child: Text('Mood logged: ${p.todayMood}  — thanks for checking in!',
                  style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.6))),
            ),
          ],

          const SizedBox(height: 24),
          const Text('Pomodoro stats',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _MiniStat('${p.pomoCount}', 'Sessions')),
            const SizedBox(width: 10),
            Expanded(child: _MiniStat('${p.focusMinutes}m', 'Focus time')),
            const SizedBox(width: 10),
            Expanded(child: _MiniStat('${p.xp}', 'XP earned')),
          ]),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label, emoji;
  final Color color;
  const _StatCard(this.value, this.label, this.emoji, this.color);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const Spacer(),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.6))),
      ]),
    );
  }
}

class _SessionBar extends StatelessWidget {
  final String label, emoji;
  final double progress;
  final Color color;
  const _SessionBar(this.label, this.emoji, this.progress, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
        const Spacer(),
        Text('${(progress * 100).round()}%',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          minHeight: 8,
          color: color,
          backgroundColor: color.withOpacity(0.12),
        ),
      ),
    ]);
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  const _MiniStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.15)),
      ),
      child: Column(children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.55))),
      ]),
    );
  }
}
