// lib/features/history/history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../dashboard/health_provider.dart';
import '../../models/health_record.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String? _selectedDate; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("History & Records", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        elevation: 0,
        actions: [
          // Date Filter Button
          IconButton(
            icon: Icon(Icons.calendar_month, color: _selectedDate == null ? Colors.grey : Theme.of(context).primaryColor),
            onPressed: _pickDate,
          ),
          // Clear Filter Button
          if (_selectedDate != null)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () {
                setState(() {
                  _selectedDate = null;
                });
              },
            ),
        ],
      ),
      body: Consumer<HealthProvider>(
        builder: (context, provider, child) {
          
          final displayList = _selectedDate == null
              ? provider.records
              : provider.records.where((r) => r.date == _selectedDate).toList();

          if (displayList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 10),
                  Text("No records found", style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: displayList.length,
            itemBuilder: (context, index) {
              final record = displayList[index];
              return _buildHistoryCard(context, record, provider);
            },
          );
        },
      ),
    );
  }

  
  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: Theme.of(context).primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // Modern History Card UI
  Widget _buildHistoryCard(BuildContext context, HealthRecord record, HealthProvider provider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                record.date, // Date
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).primaryColor),
              ),
              Row(
                children: [
                  // Edit Button
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.blueGrey, size: 22),
                    onPressed: () => _showEditDialog(context, record, provider),
                  ),
                  // Delete Button
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                    onPressed: () => _confirmDelete(context, record.id!, provider),
                  ),
                ],
              )
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem(Icons.directions_run, "${record.steps}", const Color(0xFFFFC107)),
              _statItem(Icons.local_fire_department_outlined, "${record.calories}", Colors.redAccent),
              _statItem(Icons.water_drop_outlined, "${record.water}ml", const Color(0xFF17A2B8)),
            ],
          )
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      ],
    );
  }

  
  void _confirmDelete(BuildContext context, int id, HealthProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Record?"),
        content: const Text("Are you sure you want to remove this entry?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              provider.deleteRecord(id);
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  
  void _showEditDialog(BuildContext context, HealthRecord record, HealthProvider provider) {
    final stepsController = TextEditingController(text: record.steps.toString());
    final calController = TextEditingController(text: record.calories.toString());
    final waterController = TextEditingController(text: record.water.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Update Record"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: stepsController, decoration: const InputDecoration(labelText: "Steps"), keyboardType: TextInputType.number),
              TextField(controller: calController, decoration: const InputDecoration(labelText: "Calories"), keyboardType: TextInputType.number),
              TextField(controller: waterController, decoration: const InputDecoration(labelText: "Water (ml)"), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final updatedRecord = HealthRecord(
                id: record.id,
                date: record.date,
                steps: int.tryParse(stepsController.text) ?? 0,
                calories: int.tryParse(calController.text) ?? 0,
                water: int.tryParse(waterController.text) ?? 0,
              );
              provider.updateRecord(updatedRecord);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor),
            child: const Text("Update", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}