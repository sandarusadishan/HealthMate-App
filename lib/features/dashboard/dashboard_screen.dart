import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reports/report_screen.dart';
import 'health_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    }
    if (hour < 17) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HealthProvider>(builder: (context, provider, child) {
      final stepProgress = (provider.todaySteps / 10000).clamp(0.0, 1.0);
      final percent = (stepProgress * 100).toInt();

      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 160.0,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF009688), Color(0xFF4DB6AC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_getGreeting(), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                            const SizedBox(height: 6),
                            const Text('HealthMate', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        // App Logo with a subtle gradient border
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.white.withOpacity(0.5), Colors.white.withOpacity(0.1)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const CircleAvatar(
                              radius: 24, backgroundColor: Colors.transparent, child: Padding(padding: EdgeInsets.all(4.0), child: Image(image: AssetImage('assets/images/app_logo.png')))),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Overview", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 6),
                    Text("Summary of your activity for today.", style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                    const SizedBox(height: 14),

                    // Quick action chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _actionChip(context, Icons.bar_chart, 'Reports', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen()))),
                          const SizedBox(width: 8),
                          _actionChip(context, Icons.share, 'Share', () {}),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Main Steps Card with circular progress
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFFDFDFD)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.grey.withOpacity(0.1),
                        ),
                        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 8))],
                      ),
                      child: Row(
                        children: [
                          // Circular indicator
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  value: stepProgress,
                                  strokeWidth: 10,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('$percent%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const Text('of goal', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),

                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Steps', style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 6),
                                Text('${provider.todaySteps}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(Icons.directions_walk, color: Colors.grey[700], size: 18),
                                    const SizedBox(width: 6),
                                    const Text('Goal: 10,000 steps', style: TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Small metric cards
                    LayoutBuilder(builder: (context, constraints) {
                      if (constraints.maxWidth < 400) {
                        // Narrow screen: Show cards in a column
                        return Column(
                          children: [
                            _buildMetricCard('Calories', '${provider.todayCalories} kcal', Icons.local_fire_department, Colors.redAccent, provider.todayCalories / 2500),
                            const SizedBox(height: 12),
                            _buildMetricCard('Water', '${provider.todayWater} ml', Icons.water_drop, const Color(0xFF17A2B8), provider.todayWater / 3000),
                          ],
                        );
                      }
                      // Wider screen: Show cards in a row
                      return Row(
                        children: [
                          Expanded(child: _buildMetricCard('Calories', '${provider.todayCalories} kcal', Icons.local_fire_department, Colors.redAccent, provider.todayCalories / 2500)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildMetricCard('Water', '${provider.todayWater} ml', Icons.water_drop, const Color(0xFF17A2B8), provider.todayWater / 3000)),
                        ],
                      );
                    }),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _actionChip(BuildContext context, IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 10)]),
        child: Row(
          children: [Icon(icon, size: 18, color: const Color(0xFF009688)), const SizedBox(width: 8), Text(text, style: const TextStyle(fontWeight: FontWeight.w600))],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color, double progress) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 6))]),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600)), const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
          ),
          SizedBox(
            width: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), backgroundColor: color.withOpacity(0.12), color: color, minHeight: 8),
                ),
                const SizedBox(height: 6),
                Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}