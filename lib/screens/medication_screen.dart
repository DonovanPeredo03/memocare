import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  @override
  void initState() {
    super.initState();
    loadMedications();
  }

  final List<Map<String, String>> medications = [];

  final TextEditingController medicineController = TextEditingController();

  final TextEditingController doseController = TextEditingController();

  final TextEditingController frequencyController = TextEditingController();

  final TextEditingController remainingController = TextEditingController();

  bool isPermanent = false;

  TimeOfDay selectedTime = TimeOfDay.now();

  void addMedication() {
    if (medicineController.text.isEmpty ||
        doseController.text.isEmpty ||
        frequencyController.text.isEmpty ||
        (!isPermanent && remainingController.text.isEmpty)) {
      return;
    }

    setState(() {
      medications.add({
        'medicine': medicineController.text,

        'dose': doseController.text,

        'frequency': frequencyController.text,

        'remaining': isPermanent ? '∞' : remainingController.text,

        'permanent': isPermanent.toString(),

        'time': selectedTime.format(context),
      });

      medicineController.clear();
      doseController.clear();
      frequencyController.clear();
      remainingController.clear();

      isPermanent = false;
      saveMedications();
    });
  }

  Future<void> saveMedications() async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedData = jsonEncode(medications);

    await prefs.setString('medications', encodedData);
  }

  Future<void> loadMedications() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString('medications');

    if (data != null) {
      final List<dynamic> decodedData = jsonDecode(data);

      setState(() {
        medications.clear();

        medications.addAll(
          decodedData.map((item) {
            return {
              'medicine': item['medicine'].toString(),

              'dose': item['dose']?.toString() ?? 'Sin dosis',

              'frequency': item['frequency']?.toString() ?? 'Sin frecuencia',

              'remaining': item['remaining']?.toString() ?? '∞',

              'permanent': item['permanent']?.toString() ?? 'false',

              'time': item['time'].toString(),
            };
          }),
        );
      });
    }
  }

  Widget buildMedicationCard({
    required String medicine,
    required String dose,
    required String frequency,
    required String remaining,
    required bool permanent,
    required VoidCallback onTaken,
    required String time,
    required Color color,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),

            blurRadius: 12,

            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 70,
              height: 70,

              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),

                shape: BoxShape.circle,
              ),

              child: Icon(Icons.medication, size: 38, color: color),
            ),

            const SizedBox(height: 20),

            Container(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    medicine,

                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Dosis: $dose\n'
                    'Frecuencia: $frequency\n'
                    'Horario: $time\n'
                    'Tomas restantes: $remaining',

                    style: const TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ],
              ),
            ),

            Column(
              children: [
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton.icon(
                    onPressed: onTaken,

                    icon: const Icon(Icons.check),

                    label: const Text(
                      'Marcar como tomado',

                      style: TextStyle(fontSize: 18),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Center(
                  child: IconButton(
                    onPressed: onDelete,

                    icon: const Icon(Icons.delete, color: Colors.red, size: 34),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Medicamentos'),

        centerTitle: true,

        backgroundColor: Colors.green,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const SizedBox(height: 10),

                const Text(
                  'Tus medicamentos 💊',

                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Recuerda tomar tus medicamentos a tiempo.',

                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: medicineController,

                  decoration: InputDecoration(
                    hintText: 'Nombre del medicamento',

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  value: doseController.text.isEmpty
                      ? null
                      : doseController.text,

                  items:
                      [
                        '1 tableta',
                        '2 tabletas',
                        '3 tabletas',
                        '1 cápsula',
                        '2 cápsulas',
                        '5 ml',
                        '10 ml',
                      ].map((dose) {
                        return DropdownMenuItem(value: dose, child: Text(dose));
                      }).toList(),

                  onChanged: (value) {
                    setState(() {
                      doseController.text = value!;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: 'Selecciona dosis',

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<String>(
                  value: frequencyController.text.isEmpty
                      ? null
                      : frequencyController.text,

                  items:
                      [
                        'Cada 4 horas',
                        'Cada 6 horas',
                        'Cada 8 horas',
                        'Cada 12 horas',
                        '1 vez al día',
                        '2 veces al día',
                      ].map((frequency) {
                        return DropdownMenuItem(
                          value: frequency,
                          child: Text(frequency),
                        );
                      }).toList(),

                  onChanged: (value) {
                    setState(() {
                      frequencyController.text = value!;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: 'Selecciona frecuencia',

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: remainingController,

                  keyboardType: TextInputType.number,

                  decoration: InputDecoration(
                    hintText: 'Cantidad de tomas',

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                SwitchListTile(
                  value: isPermanent,

                  onChanged: (value) {
                    setState(() {
                      isPermanent = value;
                    });
                  },

                  title: const Text('Medicamento permanente'),
                ),

                SizedBox(
                  width: double.infinity,
                  height: 60,

                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );

                      if (picked != null) {
                        setState(() {
                          selectedTime = picked;
                        });
                      }
                    },

                    icon: const Icon(Icons.access_time),

                    label: Text(
                      'Hora: ${selectedTime.format(context)}',

                      style: const TextStyle(fontSize: 18),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,

                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final String medicineName = medicineController.text;

                      final prefs = await SharedPreferences.getInstance();

                      await prefs.setBool('hasReminder', true);

                      addMedication();

                      NotificationService.showNotification(
                        title: 'Medicamento agregado 💊',

                        body: medicineName.isEmpty
                            ? 'Nuevo medicamento agregado'
                            : medicineName,
                      );

                      Navigator.pop(context);
                    },

                    icon: const Icon(Icons.add),

                    label: const Text(
                      'Agregar medicamento',

                      style: TextStyle(fontSize: 18),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,

                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                ListView.builder(
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: medications.length,

                  itemBuilder: (context, index) {
                    final medication = medications[index];

                    return buildMedicationCard(
                      medicine: medication['medicine']!,

                      dose: medication['dose'] ?? 'Sin dosis',

                      frequency: medication['frequency'] ?? 'Sin frecuencia',

                      remaining: medication['remaining'] ?? '∞',

                      permanent: medication['permanent'] == 'true',

                      time: medication['time']!,

                      color: Colors.green,

                      onTaken: () {
                        setState(() {
                          final bool permanent =
                              medication['permanent'] == 'true';

                          if (!permanent) {
                            int remaining =
                                int.tryParse(medication['remaining'] ?? '0') ??
                                0;

                            remaining--;

                            if (remaining <= 0) {
                              medications.removeAt(index);
                            } else {
                              medication['remaining'] = remaining.toString();
                            }
                          }

                          saveMedications();
                        });
                      },

                      onDelete: () {
                        setState(() {
                          medications.removeAt(index);

                          saveMedications();
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
