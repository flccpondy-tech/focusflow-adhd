import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../providers/app_provider.dart';
import '../models/task_model.dart';
import '../widgets/rescue_mode_sheet.dart';
import 'morning_screen.dart';
import 'office_screen.dart';
import 'evening_screen.dart';
import 'focus_timer_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _Dashboard(),
    const MorningScreen(),
    const OfficeScreen(),
    const EveningScreen(),
    const StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.wb_sunny_outlined),
              selectedIcon: Icon(Icons.wb_sunny), label: 'Morning'),
          NavigationDestination(icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work), label: 'Office'),
          NavigationDestination(icon: Icon(Icons.nights_stay_outlined),
              selectedIcon: Icon(Icons.nights_stay), label: 'Evening'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning! 🌅';
    if (h < 17) return 'Good afternoon! ☀️';
    return 'Good evening! 🌙';
  }

  static const _quotes = [
    'You don\'t have to be perfect. You just have to start.',
    'Small steps every day add up to big change.',
    'Progress, not perfection.',
    'Done is better than perfect.',
    'One task at a time. That\'s all.',
    'Your brain works differently — and that\'s okay.',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;
    final quote = _quotes[DateTime.now().day % _quotes.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('FocusFlow', style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: Icon(p.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: p.toggleDarkMode,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Text(_greeting(),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              _formatDate(),
              style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.6)),
            ),

            // Streak badge
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFAEEDA),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('🔥', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text('${p.streak} day streak',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                        color: Color(0xFF854F0B))),
              ]),
            ),

            const SizedBox(height: 20),

            // Overall progress circle + session rings
            Row(
              children: [
                CircularPercentIndicator(
                  radius: 52,
                  lineWidth: 8,
                  percent: p.overallProgress.clamp(0.0, 1.0),
                  center: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${(p.overallProgress * 100).round()}%',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const Text('Today', style: TextStyle(fontSize: 10)),
                  ]),
                  progressColor: cs.primary,
                  backgroundColor: cs.primary.withOpacity(0.12),
                  circularStrokeCap: CircularStrokeCap.round,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(children: [
                    _SessionRow('Morning', '🌅', p.getSessionProgress(SessionType.morning),
                        const Color(0xFFF97316)),
                    const SizedBox(height: 8),
                    _SessionRow('Office', '💼', p.getSessionProgress(SessionType.office),
                        const Color(0xFF2563EB)),
                    const SizedBox(height: 8),
                    _SessionRow('Evening', '🌙', p.getSessionProgress(SessionType.evening),
                        const Color(0xFF7C3AED)),
                  ]),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Quote card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withOpacity(0.4),
                borderRadius: BorderRadius.circular(14),
                border: Border(left: BorderSide(color: cs.primary, width: 3)),
              ),
              child: Text('"$quote"',
                  style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic,
                      color: cs.onSurface.withOpacity(0.75))),
            ),

            const SizedBox(height: 20),
            const Text('Quick actions',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                _QuickCard('Focus Timer', Icons.timer, const Color(0xFF2563EB),
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const FocusTimerScreen()))),
                _QuickCard('My Stats', Icons.bar_chart, const Color(0xFF7C3AED),
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const StatsScreen()))),
                _QuickCard('Morning', Icons.wb_sunny, const Color(0xFFF97316),
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MorningScreen()))),
                _QuickCard('Evening', Icons.nights_stay, const Color(0xFF7C3AED),
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const EveningScreen()))),
              ],
            ),

            const SizedBox(height: 16),

            // Rescue mode button
            GestureDetector(
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const RescueModeSheet(),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCEBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF09595)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFA32D2D)),
                    SizedBox(width: 8),
                    Text("I'm overwhelmed — Rescue Mode",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500,
                            color: Color(0xFFA32D2D))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _formatDate() {
    final d = DateTime.now();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _SessionRow extends StatelessWidget {
  final String label;
  final String emoji;
  final double progress;
  final Color color;
  const _SessionRow(this.label, this.emoji, this.progress, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 14)),
      const SizedBox(width: 6),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label, style: const TextStyle(fontSize: 11)),
            Text('${(progress * 100).round()}%',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 5,
              color: color,
              backgroundColor: color.withOpacity(0.15),
            ),
          ),
        ]),
      ),
    ]);
  }
}

class _QuickCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickCard(this.label, this.icon, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 22),
          const Spacer(),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color)),
        ]),
      ),
    );
  }
}
