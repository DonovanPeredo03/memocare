import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key});

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<String> defaultRoutines = [
    '☀️ Despertar',

    '🛏️ Tender cama',

    '🪥 Lavarse dientes',

    '🚿 Bañarse',

    '👕 Cambiarse',

    '💧 Tomar agua',

    '🍳 Desayunar',

    '💊 Tomar medicamento',

    '🚶 Caminar',

    '🍽️ Comer',

    '😴 Descansar',

    '🌙 Cenar',

    '🪥 Lavarse dientes',

    '🛌 Dormir',
  ];

  List<Map<String, dynamic>> routines = [];

  @override
  void initState() {
    super.initState();

    loadRoutines();
  }

  Future<void> loadRoutines() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString('routines');

    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);

      setState(() {
        routines = decoded.map((item) {
          return {
            'title': item['title'],

            'done': item['done'],

            'default': item['default'],
          };
        }).toList();
      });
    } else {
      routines = defaultRoutines.map((routine) {
        return {'title': routine, 'done': false, 'default': true};
      }).toList();

      saveRoutines();

      setState(() {});
    }
  }

  Future<void> saveRoutines() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString('routines', jsonEncode(routines));
  }

  void addRoutine() {
    if (_controller.text.trim().isEmpty) {
      return;
    }

    setState(() {
      routines.add({
        'title': _controller.text,

        'done': false,

        'default': false,
      });
    });

    saveRoutines();

    _controller.clear();
  }

  void toggleRoutine(int index) {
    setState(() {
      routines[index]['done'] = !routines[index]['done'];
    });

    saveRoutines();
  }

  void resetDay() {
    setState(() {
      routines = routines.where((routine) {
        return routine['default'] == true;
      }).toList();

      for (var routine in routines) {
        routine['done'] = false;
      }
    });

    saveRoutines();
  }

  Widget buildRoutineCard(Map<String, dynamic> routine, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),
      ),

      child: CheckboxListTile(
        value: routine['done'],

        onChanged: (_) {
          toggleRoutine(index);
        },

        title: Text(
          routine['title'],

          style: TextStyle(
            fontSize: 20,

            decoration: routine['done'] ? TextDecoration.lineThrough : null,
          ),
        ),

        activeColor: Colors.blue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Rutinas'),

        centerTitle: true,

        backgroundColor: Colors.blue,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            TextField(
              controller: _controller,

              decoration: InputDecoration(
                hintText: 'Agregar rutina personalizada...',

                filled: true,

                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),

                  borderSide: BorderSide.none,
                ),

                contentPadding: const EdgeInsets.all(20),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              height: 55,

              child: ElevatedButton(
                onPressed: addRoutine,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,

                  foregroundColor: Colors.white,
                ),

                child: const Text(
                  'Agregar Rutina',

                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Expanded(
              child: ListView(
                children: [
                  const Text(
                    '☀️ Rutinas Diarias',

                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  ...routines
                      .where((routine) => routine['default'] == true)
                      .map((routine) {
                        final index = routines.indexOf(routine);

                        return buildRoutineCard(routine, index);
                      }),

                  const SizedBox(height: 30),

                  const Text(
                    '✨ Rutinas Personalizadas',

                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  ...routines
                      .where((routine) => routine['default'] == false)
                      .map((routine) {
                        final index = routines.indexOf(routine);

                        return buildRoutineCard(routine, index);
                      }),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              height: 55,

              child: ElevatedButton(
                onPressed: resetDay,

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,

                  foregroundColor: Colors.white,
                ),

                child: const Text(
                  'Reiniciar Día',

                  style: TextStyle(fontSize: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
