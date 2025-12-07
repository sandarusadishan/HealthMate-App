import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../dashboard/health_provider.dart';
import '../../models/health_record.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int _selectedIndex = 0; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Analytics & Reports", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        elevation: 0,
      ),
      body: Consumer<HealthProvider>(
        builder: (context, provider, child) {
          
          List<BarChartGroupData> chartData = _prepareChartData(provider.records);
          
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      _buildTab("Daily", 0),
                      _buildTab("Weekly", 1),
                      _buildTab("Monthly", 2),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getChartTitle(),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                        ),
                        const SizedBox(height: 10),
                        const Text("Steps Overview", style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 20),
                        
                        
                        Expanded(
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: 15000, 
                              barTouchData: BarTouchData(
                                touchTooltipData: BarTouchTooltipData(
                                  getTooltipColor: (_) => Colors.blueGrey,
                                ),
                              ),
                              titlesData: FlTitlesData(
                                show: true,
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) => _getBottomTitles(value, meta),
                                    reservedSize: 30,
                                  ),
                                ),
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: const FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              barGroups: chartData,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Tab Button Design
  Widget _buildTab(String text, int index) {
    bool isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  String _getChartTitle() {
    if (_selectedIndex == 0) return "Last 7 Days";
    if (_selectedIndex == 1) return "Last 4 Weeks";
    return "Last 6 Months";
  }

  // --- Chart Data Logic (Brain of the Chart) ---
  List<BarChartGroupData> _prepareChartData(List<HealthRecord> records) {
    List<BarChartGroupData> bars = [];
    DateTime now = DateTime.now();

    if (_selectedIndex == 0) {
      // --- DAILY VIEW (Last 7 Days) ---
      for (int i = 6; i >= 0; i--) {
        DateTime date = now.subtract(Duration(days: i));
        String dateStr = DateFormat('yyyy-MM-dd').format(date);
        
        
        var record = records.firstWhere(
          (r) => r.date == dateStr, 
          orElse: () => HealthRecord(date: dateStr, steps: 0, calories: 0, water: 0),
        );

        bars.add(_makeBar(i, record.steps.toDouble(), const Color(0xFF28A745))); // Green
      }
    } else if (_selectedIndex == 1) {
      for (int i = 3; i >= 0; i--) {
        double totalSteps = 0;
        
        for (int d = 0; d < 7; d++) {
           DateTime date = now.subtract(Duration(days: (i * 7) + d));
           String dateStr = DateFormat('yyyy-MM-dd').format(date);
           var record = records.firstWhere((r) => r.date == dateStr, orElse: () => HealthRecord(date: '', steps: 0, calories: 0, water: 0));
           totalSteps += record.steps;
        }
        bars.add(_makeBar(i, totalSteps, const Color(0xFFFFC107))); // Amber
      }
    } else {
      // --- MONTHLY VIEW (Last 6 Months) ---
      for (int i = 5; i >= 0; i--) {
        double totalSteps = 0;
        DateTime monthDate = DateTime(now.year, now.month - i, 1);
        String monthStr = DateFormat('yyyy-MM').format(monthDate);

        
        for (var rec in records) {
          if (rec.date.startsWith(monthStr)) {
            totalSteps += rec.steps;
          }
        }
        bars.add(_makeBar(i, totalSteps, const Color(0xFF009688))); // Teal
      }
    }
    return bars;
  }

  BarChartGroupData _makeBar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 15,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(show: true, toY: 15000, color: Colors.grey.shade100),
        ),
      ],
    );
  }

  
  Widget _getBottomTitles(double value, TitleMeta meta) {
    const style = TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 10);
    String text = '';
    DateTime now = DateTime.now();

    if (_selectedIndex == 0) {
      
      DateTime date = now.subtract(Duration(days: 6 - value.toInt()));
      text = DateFormat('E').format(date);
    } else if (_selectedIndex == 1) {
      // Weekly: W1, W2
      text = 'W${value.toInt() + 1}';
    } else {
      // Monthly: Jan, Feb
      DateTime date = DateTime(now.year, now.month - (5 - value.toInt()), 1);
      text = DateFormat('MMM').format(date);
    }

    return Text(text, style: style);
  }
}