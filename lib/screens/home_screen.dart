import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';
import '../db/database_helper.dart';
import 'add_meal_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DatabaseHelper dbHelper;
  List<Meal> meals = [];
  final DateTime today = DateTime.now();

  int _waterConsumed = 0;
  int _waterGoal = 2000;

  bool sortAscending = true;
  int calorieNorm = 2000;

  @override
  void initState() {
    super.initState();
    dbHelper = DatabaseHelper();
    _loadSettings();
    _loadData();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      calorieNorm = prefs.getInt('calorie_goal') ?? 2000;
      _waterGoal = prefs.getInt('water_goal') ?? 2000;
    });
  }

  Future<void> _loadData() async {
    final dateStr = today.toString().split(' ')[0];
    final loadedMeals = await dbHelper.getMealsByDate(dateStr);
    final water = await dbHelper.getWaterForDate(dateStr);

    setState(() {
      meals = loadedMeals;
      _waterConsumed = water;
      _sortMeals();
    });
  }

  void _addWater(int amount) {
    setState(() {
      _waterConsumed += amount;
      if (_waterConsumed < 0) _waterConsumed = 0;
    });
    final dateStr = today.toString().split(' ')[0];
    dbHelper.updateWater(dateStr, _waterConsumed);
  }

  void _sortMeals() {
    if (sortAscending) {
      meals.sort((a, b) => a.calories.compareTo(b.calories));
    } else {
      meals.sort((a, b) => b.calories.compareTo(a.calories));
    }
  }

  Future<void> _deleteMeal(int id) async {
    await dbHelper.deleteMeal(id);
    _loadData();
  }

  int _getTotalCalories() {
    return meals.fold(0, (sum, meal) => sum + meal.calories);
  }

  // карта води
  Widget _buildWaterTracker() {
    double progress = (_waterConsumed / _waterGoal).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.water_drop_rounded,
                    color: Colors.blueAccent,
                    size: 28,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "Водний баланс",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
              Text(
                "$_waterConsumed / $_waterGoal мл",
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.blueAccent,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 20,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Colors.blueAccent,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildWaterButton(
                -200,
                "-200",
                Colors.blue.withOpacity(0.3),
                Colors.blue.shade800,
              ),
              _buildWaterButton(
                200,
                "+200 мл",
                Colors.white,
                Colors.blueAccent,
                isMain: true,
              ),
              _buildWaterButton(
                500,
                "+500",
                Colors.blue.withOpacity(0.3),
                Colors.blue.shade800,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterButton(
    int amount,
    String label,
    Color bg,
    Color text, {
    bool isMain = false,
  }) {
    return InkWell(
      onTap: () => _addWater(amount),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMain ? 24 : 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isMain ? Colors.blueAccent : Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: isMain
              ? [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
          border: isMain ? null : Border.all(color: Colors.blue.shade100),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isMain ? Colors.white : text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalCalories = _getTotalCalories();
    final progress = (totalCalories / calorieNorm).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сьогодні'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_rounded),
            tooltip: 'Профіль BMI',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
              if (result == true) _loadSettings();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // картка калорій
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4CAF50).withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'З\'їдено',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$totalCalories',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8.0, left: 5),
                      child: Text(
                        'ккал',
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        'ціль: $calorieNorm',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 12,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // трекер води
          _buildWaterTracker(),

          // список прийомів їжі
          Expanded(
            child: meals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Opacity(
                          opacity: 0.8,
                          child: Image.asset(
                            'assets/images/empty_state.png',
                            width: 200,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Час підкріпитися!',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Додайте свій перший прийом їжі',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.08),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            width: 55,
                            height: 55,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Image.asset(
                              meal.imagePath,
                              fit: BoxFit.contain,
                              errorBuilder: (c, o, s) => const Icon(
                                Icons.fastfood,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          title: Text(
                            meal.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  meal.category,
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize
                                .min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${meal.calories}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF4CAF50),
                                      fontSize: 18,
                                    ),
                                  ),
                                  const Text(
                                    'ккал',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                width: 12,
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => _deleteMeal(
                                  meal.id!,
                                ),
                                tooltip: "Видалити",
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: SizedBox(
        height: 65,
        width: 65,
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddMealScreen(selectedDate: today),
              ),
            ).then((_) => _loadData());
          },
          backgroundColor: const Color(0xFFFF9800),
          elevation: 10,
          shape: const CircleBorder(),
          child: const Icon(Icons.add_rounded, size: 32, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
