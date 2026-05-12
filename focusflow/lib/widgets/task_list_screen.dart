import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/app_provider.dart';
import '../models/task_model.dart';

class TaskListScreen extends StatefulWidget {
  final String title;
  final String timeRange;
  final SessionType session;
  final Color themeColor;
  final Color lightColor;
  final IconData headerIcon;
  final Widget? extraBottom;

  const TaskListScreen({
    super.key,
    required this.title,
    required this.timeRange,
    required this.session,
    required this.themeColor,
    required this.lightColor,
    required this.headerIcon,
    this.extraBottom,
  });

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 600));
  }

  @override
  void dispose() { _confetti.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final tasks = p.getTasksForSession(widget.session);
    final progress = p.getSessionProgress(widget.session);
    final done = tasks.where((t) => t.isDone).length;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: widget.lightColor,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Header banner
              Container(
                width: double.infinity,
                color: widget.lightColor,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.timeRange,
                          style: TextStyle(fontSize: 12,
                              color: widget.themeColor.withOpacity(0.8))),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 8,
                          color: widget.themeColor,
                          backgroundColor: widget.themeColor.withOpacity(0.15),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('$done of ${tasks.length} done  •  ${(progress * 100).round()}%',
                          style: TextStyle(fontSize: 11,
                              color: widget.themeColor.withOpacity(0.8))),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Icon(widget.headerIcon, size: 40,
                      color: widget.themeColor.withOpacity(0.3)),
                ]),
              ),

              // Tasks
              Expanded(
                child: tasks.isEmpty
                    ? Center(child: Text('No tasks yet.',
                        style: TextStyle(color: cs.onSurface.withOpacity(0.5))))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: tasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _TaskTile(
                          task: tasks[i],
                          themeColor: widget.themeColor,
                          onTap: () {
                            p.toggleTask(tasks[i].id);
                            if (!tasks[i].isDone) _confetti.play();
                          },
                        ),
                      ),
              ),

              if (widget.extraBottom != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: widget.extraBottom!,
                ),
            ],
          ),

          // Confetti burst
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 20,
              colors: [widget.themeColor, Colors.amber, Colors.green, Colors.pink],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final Task task;
  final Color themeColor;
  final VoidCallback onTap;
  const _TaskTile({required this.task, required this.themeColor, required this.onTap});

  Color _priorityColor(String p) {
    switch (p) {
      case 'high': return const Color(0xFFA32D2D);
      case 'low': return const Color(0xFF3B6D11);
      default: return const Color(0xFF854F0B);
    }
  }

  Color _priorityBg(String p) {
    switch (p) {
      case 'high': return const Color(0xFFFCEBEB);
      case 'low': return const Color(0xFFEAF3DE);
      default: return const Color(0xFFFAEEDA);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: task.isDone ? 0.55 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: task.isDone
                  ? themeColor.withOpacity(0.3)
                  : cs.outline.withOpacity(0.2),
            ),
          ),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26, height: 26,
              decoration: BoxDecoration(
                color: task.isDone ? themeColor : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: task.isDone ? themeColor : cs.outline.withOpacity(0.4),
                  width: 2,
                ),
              ),
              child: task.isDone
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(task.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      decoration: task.isDone ? TextDecoration.lineThrough : null,
                      color: task.isDone
                          ? cs.onSurface.withOpacity(0.5)
                          : cs.onSurface,
                    )),
                if (task.deadline != null && task.deadline!.isNotEmpty)
                  Text(task.deadline!,
                      style: TextStyle(fontSize: 11,
                          color: cs.onSurface.withOpacity(0.5))),
              ]),
            ),
            if (task.session == SessionType.office)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _priorityBg(task.priority),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  task.priority == 'mid' ? 'Medium' : task.priority[0].toUpperCase() + task.priority.substring(1),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500,
                      color: _priorityColor(task.priority)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
