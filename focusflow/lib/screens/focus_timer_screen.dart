import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/app_provider.dart';

class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({super.key});
  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  int _totalSeconds = 25 * 60;
  int _remaining = 25 * 60;
  bool _running = false;
  String _mode = 'Focus time';
  Timer? _timer;
  int _selectedMinutes = 25;

  void _setTimer(int minutes, String mode) {
    _timer?.cancel();
    setState(() {
      _totalSeconds = minutes * 60;
      _remaining = minutes * 60;
      _running = false;
      _mode = mode;
      _selectedMinutes = minutes;
    });
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_remaining <= 0) {
          _timer?.cancel();
          setState(() => _running = false);
          _onComplete();
        } else {
          setState(() => _remaining--);
        }
      });
    }
  }

  void _onComplete() {
    final p = context.read<AppProvider>();
    if (_mode == 'Focus time') {
      p.completePomodoro(_selectedMinutes);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🎉 Pomodoro complete! Take a break.'),
            backgroundColor: Color(0xFF2563EB)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Break over — ready to focus! 💪')),
      );
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() { _remaining = _totalSeconds; _running = false; });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  String get _timeString {
    final m = _remaining ~/ 60, s = _remaining % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _progress => _remaining / _totalSeconds;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFEFF6FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          // Timer presets
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _PresetBtn('25m', 25, 'Focus time', _selectedMinutes, _setTimer),
            const SizedBox(width: 8),
            _PresetBtn('5m', 5, 'Short break', _selectedMinutes, _setTimer),
            const SizedBox(width: 8),
            _PresetBtn('15m', 15, 'Long break', _selectedMinutes, _setTimer),
          ]),
          const SizedBox(height: 40),

          // Timer circle
          Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: 200, height: 200,
              child: CircularProgressIndicator(
                value: _progress,
                strokeWidth: 10,
                color: const Color(0xFF2563EB),
                backgroundColor: const Color(0xFF2563EB).withOpacity(0.12),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_timeString,
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w300,
                      letterSpacing: -1)),
              Text(_mode, style: TextStyle(fontSize: 13,
                  color: cs.onSurface.withOpacity(0.6))),
            ]),
          ]),
          const SizedBox(height: 40),

          // Controls
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            FilledButton.icon(
              onPressed: _toggle,
              icon: Icon(_running ? Icons.pause : Icons.play_arrow),
              label: Text(_running ? 'Pause' : 'Start'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                minimumSize: const Size(120, 46),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(100, 46)),
            ),
          ]),
          const SizedBox(height: 32),

          // Stats
          Row(children: [
            Expanded(child: _StatCard('${p.pomoCount}', 'Pomodoros', const Color(0xFF2563EB))),
            const SizedBox(width: 12),
            Expanded(child: _StatCard('${p.focusMinutes}m', 'Focus time', const Color(0xFF7C3AED))),
          ]),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '"The secret of getting ahead is getting started." – Mark Twain',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ),
        ]),
      ),
    );
  }
}

class _PresetBtn extends StatelessWidget {
  final String label;
  final int minutes;
  final String mode;
  final int selected;
  final Function(int, String) onTap;
  const _PresetBtn(this.label, this.minutes, this.mode, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final active = selected == minutes;
    return GestureDetector(
      onTap: () => onTap(minutes, mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: active ? const Color(0xFF2563EB) : Colors.grey.withOpacity(0.3)),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                color: active ? Colors.white : null)),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final Color color;
  const _StatCard(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.2)),
      ),
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: color)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.6))),
      ]),
    );
  }
}
