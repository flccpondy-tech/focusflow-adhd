import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class RescueModeSheet extends StatefulWidget {
  const RescueModeSheet({super.key});
  @override
  State<RescueModeSheet> createState() => _RescueModeSheetState();
}

class _RescueModeSheetState extends State<RescueModeSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _breathCtrl;
  late Animation<double> _breathAnim;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);
    _breathAnim = Tween<double>(begin: 0.85, end: 1.15)
        .animate(CurvedAnimation(parent: _breathCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _breathCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final nextTasks = p.nextPendingTasks;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Breathing circle
        ScaleTransition(
          scale: _breathAnim,
          child: Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF93C5FD), width: 2),
            ),
            child: const Center(child: Text('🌊', style: TextStyle(fontSize: 36))),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Take a breath',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text("You're doing okay. Focus on just these 3 things:",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey)),
        const SizedBox(height: 16),

        // Next 3 tasks
        if (nextTasks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Row(children: [
              Icon(Icons.check_circle, color: Color(0xFF10B981)),
              SizedBox(width: 8),
              Text('All tasks done! Amazing!'),
            ]),
          )
        else
          ...nextTasks.map((t) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Icon(Icons.radio_button_unchecked,
                      color: Color(0xFF2563EB), size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t.label, style: const TextStyle(fontSize: 14))),
                ]),
              )),

        const SizedBox(height: 12),
        const Text('"Small progress is still progress. You\'ve got this."',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic,
                color: Colors.grey)),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.check),
            label: const Text("I'm ready"),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              minimumSize: const Size.fromHeight(46),
            ),
          ),
        ),
      ]),
    );
  }
}
