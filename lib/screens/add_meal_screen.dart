import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Додали для форматування дати
import '../models/meal.dart';
import '../db/database_helper.dart';

class AddMealScreen extends StatefulWidget {
  final DateTime selectedDate;

  const AddMealScreen({Key? key, required this.selectedDate}) : super(key: key);

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  late DatabaseHelper dbHelper;
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  
  String _selectedCategory = 'Сніданок';
  
  late DateTime _currentDate;

  final List<String> _foodAssets = [
    'assets/images/salad.png',
    'assets/images/meat.png',
    'assets/images/soup.png',
    'assets/images/fruit.png',
    'assets/images/coffee.png',
    'assets/images/dessert.png',
    'assets/images/burger.png',
    'assets/images/bread.png',
    'assets/images/egg.png',
    'assets/images/cake.png',
    'assets/images/fish.png',
    'assets/images/sandwich.png',
    'assets/images/sushi.png',
    'assets/images/yogurt.png',
  ];

  final Map<String, String> _categoryImages = {
    'Сніданок': 'assets/images/breakfast.png',
    'Обід': 'assets/images/lunch.png',
    'Вечеря': 'assets/images/dinner.png',
    'Перекус': 'assets/images/snack.png',
  };

  List<String> get _categories => _categoryImages.keys.toList();

  String _selectedImage = 'assets/images/salad.png';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    dbHelper = DatabaseHelper();
    _currentDate = widget.selectedDate;
  }

  // функція вибору дати 
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _currentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _currentDate) {
      setState(() {
        _currentDate = picked;
      });
    }
  }

  Widget _buildImageGallery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Оберіть іконку страви:", 
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true, 
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _foodAssets.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final assetPath = _foodAssets[index];
            final isSelected = _selectedImage == assetPath;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedImage = assetPath;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.green.withOpacity(0.15) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF4CAF50) : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Image.asset(assetPath, fit: BoxFit.contain),
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _saveMeal() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final dateStr = DateFormat('yyyy-MM-dd').format(_currentDate);
        
        final newMeal = Meal(
          title: _titleController.text.trim(),
          calories: int.parse(_caloriesController.text),
          date: dateStr,
          category: _selectedCategory,
          imagePath: _selectedImage,
        );

        await dbHelper.insertMeal(newMeal);
        if (mounted) Navigator.pop(context);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Додати запис')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              InkWell(
                onTap: _pickDate, 
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_month, color: Colors.blue),
                          const SizedBox(width: 12),
                          Text(
                            'Дата: ${DateFormat('dd.MM.yyyy').format(_currentDate)}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const Icon(Icons.edit, size: 18, color: Colors.blueGrey), // Іконка редагування
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Назва страви', prefixIcon: Icon(Icons.edit)),
                validator: (val) => val!.isEmpty ? 'Введіть назву' : null,
              ),
              const SizedBox(height: 15),
              
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Час прийому'),
                items: _categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Row(
                      children: [
                        Image.asset(
                          _categoryImages[category]!, 
                          width: 24, 
                          height: 24
                        ),
                        const SizedBox(width: 12),
                        Text(category),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              
              const SizedBox(height: 15),

              TextFormField(
                controller: _caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Калорії', suffixText: 'ккал', prefixIcon: Icon(Icons.local_fire_department)),
                validator: (val) => val!.isEmpty ? 'Введіть число' : null,
              ),
              const SizedBox(height: 25),
              
              _buildImageGallery(),

              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveMeal,
                  child: const Text('Зберегти'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}