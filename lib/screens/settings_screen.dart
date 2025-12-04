import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme_config.dart'; 

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _calorieController = TextEditingController();
  final TextEditingController _waterController = TextEditingController();
  bool _isDark = false;
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _calorieController.text = (prefs.getInt('calorie_goal') ?? 2000).toString();
      _waterController.text = (prefs.getInt('water_goal') ?? 2000).toString();
      _isDark = prefs.getBool('is_dark_mode') ?? false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (_calorieController.text.isNotEmpty) {
      await prefs.setInt('calorie_goal', int.parse(_calorieController.text));
    }
    if (_waterController.text.isNotEmpty) {
      await prefs.setInt('water_goal', int.parse(_waterController.text));
    }
    
    // збереження теми
    await prefs.setBool('is_dark_mode', _isDark);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Збережено!')));
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Налаштування')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //темна тема
            SwitchListTile(
              title: const Text("Темна тема", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: const Text("Увімкнути нічний режим"),
              secondary: Icon(Icons.dark_mode, color: _isDark ? Colors.purple : Colors.grey),
              value: _isDark,
              onChanged: (val) {
                setState(() {
                  _isDark = val;
                  themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                });
              },
            ),
            const Divider(),
            const SizedBox(height: 20),

            const Text('Денна норма калорій:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _calorieController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                suffixText: 'ккал',
                prefixIcon: Icon(Icons.local_fire_department),
              ),
            ),
            
            const SizedBox(height: 20),

            const Text('Денна норма води:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _waterController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                suffixText: 'мл',
                prefixIcon: Icon(Icons.water_drop),
              ),
            ),

            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveSettings,
                child: const Text('Зберегти зміни'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}