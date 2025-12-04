import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  
  String _gender = 'male';
  double _bmi = 0.0;
  String _bmiResult = "";
  Color _statusColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // завантаження збережених даних
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _heightController.text = prefs.getString('user_height') ?? '';
      _weightController.text = prefs.getString('user_weight') ?? '';
      _ageController.text = prefs.getString('user_age') ?? '';
      _gender = prefs.getString('user_gender') ?? 'male';
      _calculateBMI(); 
    });
  }

  Future<void> _saveProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_height', _heightController.text);
    await prefs.setString('user_weight', _weightController.text);
    await prefs.setString('user_age', _ageController.text);
    await prefs.setString('user_gender', _gender);
    
    _calculateBMI();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Дані профілю оновлено!')),
      );
    }
  }

  // розрах BMI
  void _calculateBMI() {
    double? height = double.tryParse(_heightController.text);
    double? weight = double.tryParse(_weightController.text);

    if (height != null && weight != null && height > 0 && weight > 0) {
      double heightInMeters = height / 100;
      double bmiValue = weight / (heightInMeters * heightInMeters);

      String result;
      Color color;

      if (bmiValue < 18.5) {
        result = "Дефіцит маси";
        color = Colors.blue;
      } else if (bmiValue < 25) {
        result = "Норма";
        color = Colors.green;
      } else if (bmiValue < 30) {
        result = "Надмірна вага";
        color = Colors.orange;
      } else {
        result = "Ожиріння";
        color = Colors.red;
      }

      setState(() {
        _bmi = bmiValue;
        _bmiResult = result;
        _statusColor = color;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мій профіль')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            //результат
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: _statusColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))
                ],
                border: Border.all(color: _statusColor.withOpacity(0.5), width: 2),
              ),
              child: Column(
                children: [
                  const Text("Ваш Індекс Маси Тіла (BMI)", style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 10),
                  Text(
                    _bmi > 0 ? _bmi.toStringAsFixed(1) : "--.-",
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: _statusColor),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _bmiResult.isEmpty ? "Введіть параметри" : _bmiResult,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _statusColor),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 25),
            // вибір статі
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _gender = 'male'),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: _gender == 'male' ? Colors.blue.withOpacity(0.2) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: _gender == 'male' ? Colors.blue : Colors.grey.shade300, width: 2),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.male, size: 40, color: _gender == 'male' ? Colors.blue : Colors.grey),
                          const Text("Чоловік", style: TextStyle(fontWeight: FontWeight.bold))
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _gender = 'female'),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: _gender == 'female' ? Colors.pink.withOpacity(0.2) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: _gender == 'female' ? Colors.pink : Colors.grey.shade300, width: 2),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.female, size: 40, color: _gender == 'female' ? Colors.pink : Colors.grey),
                          const Text("Жінка", style: TextStyle(fontWeight: FontWeight.bold))
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildInputCard("Вага (кг)", _weightController),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildInputCard("Зріст (см)", _heightController),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildInputCard("Вік", _ageController),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveProfileData,
                child: const Text("Розрахувати та Зберегти", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: "0",
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            fillColor: Colors.white,
            filled: true,
          ),
        ),
      ],
    );
  }
}