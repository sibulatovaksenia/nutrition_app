// lib/widgets/meal_card.dart
// ОПЦІОНАЛЬНИЙ файл: витягування MealCard в окремий widget для чистого коду

import 'package:flutter/material.dart';
import '../models/meal.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onDelete;

  const MealCard({
    Key? key,
    required this.meal,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        // Ліва частина: калорійність в кольоровому квадраті
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '${meal.calories}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        // Центр: назва та калорійність
        title: Text(meal.title),
        subtitle: Text('${meal.calories} ккал'),
        // Права частина: кнопка видалення
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}