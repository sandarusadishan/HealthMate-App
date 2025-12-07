class HealthRecord {
  final int? id;
  final String date;
  final int steps;
  final int calories;
  final int water;

  HealthRecord({
    this.id,
    required this.date,
    required this.steps,
    required this.calories,
    required this.water,
  });

  // 1. Database එකට දාන්න ලේසි වෙන්න Map එකක් බවට හරවනවා
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'steps': steps,
      'calories': calories,
      'water': water,
    };
  }

  // 2. Database එකෙන් එන Data (Map) ආපහු අපිට තේරෙන Object එකක් කරනවා
  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'],
      date: map['date'],
      steps: map['steps'],
      calories: map['calories'],
      water: map['water'],
    );
  }
}