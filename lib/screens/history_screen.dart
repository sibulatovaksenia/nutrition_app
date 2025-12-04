import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/meal.dart';
import '../db/database_helper.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DatabaseHelper dbHelper;

  List<Meal> _allMealsList = [];
  Map<String, int> _waterHistory = {};

  Map<String, List<Meal>> groupedMeals = {};
  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    dbHelper = DatabaseHelper();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final allMeals = await dbHelper.getAllMeals();
    final allWater = await dbHelper.getAllWaterHistory();
    setState(() {
      _allMealsList = allMeals;
      _waterHistory = allWater;
      _filterMeals('');
      _isLoading = false;
    });
  }

  void _filterMeals(String query) {
    final lowerQuery = query.toLowerCase();

    // по назві страви по даті
    final filteredList = _allMealsList.where((meal) {
      return meal.title.toLowerCase().contains(lowerQuery) ||
          meal.category.toLowerCase().contains(lowerQuery) ||
          meal.date.contains(lowerQuery);
    }).toList();

    Map<String, List<Meal>> tempGrouped = {};
    for (var meal in filteredList) {
      if (!tempGrouped.containsKey(meal.date)) {
        tempGrouped[meal.date] = [];
      }
      tempGrouped[meal.date]!.add(meal);
    }

    setState(() {
      groupedMeals = tempGrouped;
    });
  }

  // через календар для пошуку
  void _pickDateSearch() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      String dateStr = DateFormat('yyyy-MM-dd').format(picked);
      _searchController.text = dateStr;
      _filterMeals(dateStr);
    }
  }

  int _calculateDailyCalories(List<Meal> meals) {
    return meals.fold(0, (sum, item) => sum + item.calories);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Історія')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Пошук (страва або дата)',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: _filterMeals,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _pickDateSearch,
                  icon: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF4CAF50),
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : groupedMeals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_toggle_off,
                          size: 64,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _searchController.text.isEmpty
                              ? 'Історія порожня'
                              : 'Нічого не знайдено',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: groupedMeals.keys.length,
                    itemBuilder: (context, index) {
                      String dateKey = groupedMeals.keys.elementAt(index);
                      List<Meal> mealsForDay = groupedMeals[dateKey]!;
                      int totalCals = _calculateDailyCalories(mealsForDay);
                      int waterAmount = _waterHistory[dateKey] ?? 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                color: Colors.blue,
                              ),
                            ),
                            title: Text(
                              dateKey ==
                                      DateFormat(
                                        'yyyy-MM-dd',
                                      ).format(DateTime.now())
                                  ? 'Сьогодні'
                                  : dateKey,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                const Icon(
                                  Icons.local_fire_department,
                                  size: 14,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$totalCals ккал',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                const Icon(
                                  Icons.water_drop,
                                  size: 14,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$waterAmount мл',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            children: [
                              ...mealsForDay.map((meal) {
                                return Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: Colors.grey.shade100,
                                      ),
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 4,
                                    ),
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Image.asset(
                                        meal.imagePath,
                                        fit: BoxFit.contain,
                                        errorBuilder: (c, o, s) => const Icon(
                                          Icons.fastfood,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      meal.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Text(
                                      meal.category,
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                    trailing: Text(
                                      '${meal.calories} ккал',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4CAF50),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
