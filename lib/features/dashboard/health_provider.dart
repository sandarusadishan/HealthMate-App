import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/database/db_helper.dart';
import '../../models/health_record.dart';

class HealthProvider extends ChangeNotifier {
  List<HealthRecord> _records = [];
  int _todaySteps = 0;
  int _todayCalories = 0;
  int _todayWater = 0;

  List<HealthRecord> get records => _records;
  int get todaySteps => _todaySteps;
  int get todayCalories => _todayCalories;
  int get todayWater => _todayWater;

  Future<void> loadRecords() async {
    final dataList = await DatabaseHelper.instance.getAllRecords();
    _records = dataList.map((item) => HealthRecord.fromMap(item)).toList();
    calculateTodaySummary();
    notifyListeners();
  }

  Future<void> addRecord(int steps, int calories, int water, {String? date}) async {
    final String recordDate = date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());

    final newRecord = HealthRecord(
      date: recordDate,
      steps: steps,
      calories: calories,
      water: water,
    );

    await DatabaseHelper.instance.insertRecord(newRecord.toMap());
    await loadRecords();
  }

  // --- Newly added Update Function ---
  Future<void> updateRecord(HealthRecord record) async {
    await DatabaseHelper.instance.updateRecord(record.toMap());
    await loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    await DatabaseHelper.instance.deleteRecord(id);
    await loadRecords();
  }

  void calculateTodaySummary() {
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    
    // Filter all records for today
    final todayRecords = _records.where((r) => r.date == todayDate).toList();

    // First, reset the values to zero
    _todaySteps = 0;
    _todayCalories = 0;
    _todayWater = 0;

    // Loop over today's records and sum the values
    for (var record in todayRecords) {
      _todaySteps += record.steps;
      _todayCalories += record.calories;
      _todayWater += record.water;
    }
  }
}