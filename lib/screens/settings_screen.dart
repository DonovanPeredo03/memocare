import 'package:flutter/material.dart';
import '../services/accessibility_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool largeText = false;
  bool highContrast = false;
  bool colorBlindMode = false;

  @override
  void initState() {
    super.initState();

    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      largeText = prefs.getBool('largeText') ?? false;

      highContrast = prefs.getBool('highContrast') ?? false;

      colorBlindMode = prefs.getBool('colorBlindMode') ?? false;
    });

    AccessibilityService.largeText = largeText;

    AccessibilityService.highContrast = highContrast;

    AccessibilityService.colorBlindMode = colorBlindMode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Accesibilidad'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const SizedBox(height: 10),

                const Text(
                  'Configuración de accesibilidad ⚙️',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Personaliza MemoCare para una mejor experiencia.',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),

                const SizedBox(height: 30),

                SwitchListTile(
                  value: largeText,

                  onChanged: (value) {
                    setState(() {
                      largeText = value;

                      AccessibilityService.largeText = value;
                    });

                    SharedPreferences.getInstance().then((prefs) {
                      prefs.setBool('largeText', value);
                    });
                  },

                  title: const Text(
                    'Texto grande',
                    style: TextStyle(fontSize: 20),
                  ),

                  subtitle: const Text('Aumenta el tamaño del texto.'),
                ),

                const SizedBox(height: 10),

                SwitchListTile(
                  value: highContrast,

                  onChanged: (value) {
                    setState(() {
                      highContrast = value;

                      AccessibilityService.highContrast = value;
                    });

                    SharedPreferences.getInstance().then((prefs) {
                      prefs.setBool('highContrast', value);
                    });
                  },

                  title: const Text(
                    'Alto contraste',
                    style: TextStyle(fontSize: 20),
                  ),

                  subtitle: const Text('Mejora la visibilidad.'),
                ),

                const SizedBox(height: 10),

                SwitchListTile(
                  value: colorBlindMode,

                  onChanged: (value) {
                    setState(() {
                      colorBlindMode = value;

                      AccessibilityService.colorBlindMode = value;
                    });

                    SharedPreferences.getInstance().then((prefs) {
                      prefs.setBool('colorBlindMode', value);
                    });
                  },

                  title: const Text(
                    'Modo daltónico',
                    style: TextStyle(fontSize: 20),
                  ),

                  subtitle: const Text('Optimiza colores para daltonismo.'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
