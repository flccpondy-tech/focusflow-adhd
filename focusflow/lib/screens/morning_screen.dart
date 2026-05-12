import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../widgets/task_list_screen.dart';

class MorningScreen extends StatelessWidget {
  const MorningScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return TaskListScreen(
      title: 'Morning Routine',
      timeRange: '6:00 AM – 10:00 AM',
      session: SessionType.morning,
      themeColor: const Color(0xFFF97316),
      lightColor: const Color(0xFFFFF7ED),
      headerIcon: Icons.wb_sunny,
    );
  }
}
