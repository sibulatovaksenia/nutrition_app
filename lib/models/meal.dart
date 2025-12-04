class Meal {
  final int? id;
  final String title;
  final int calories;
  final String date; 
  final String category;
  final String imagePath;

  Meal({
    this.id,
    required this.title,
    required this.calories,
    required this.date,
    required this.category,
    required this.imagePath,
  });

  /// конвертація в Map для збереження в БД
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'calories': calories,
      'date': date,
      'category': category,
      'imagePath': imagePath,
    };
  }

  /// навпаки
  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id'],
      title: map['title'],
      calories: map['calories'],
      date: map['date'],
      category: map['category'],
      imagePath: map['imagePath'] ?? 'assets/images/salad.png'
    );
  }

  String get formattedDate {
    try {
      final dt = DateTime.parse(date);
      return "${dt.day}.${dt.month}.${dt.year}";
    } catch (e) {
      return date;
    }
  }
}