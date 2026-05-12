import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final List<Map<String, String>> familyMembers = [
    {'name': 'María', 'relation': 'Hija', 'phone': '3331111111'},

    {'name': 'José', 'relation': 'Nieto', 'phone': '3332222222'},

    {'name': 'Ana', 'relation': 'Esposa', 'phone': '3333333333'},
  ];
  final TextEditingController nameController = TextEditingController();

  final TextEditingController relationController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadFamilyMembers();
  }

  // Realiza llamada telefónica al familiar seleccionado
  Future<void> callFamilyMember(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);

    await launchUrl(phoneUri);
  }

  void addFamilyMember() {
    if (nameController.text.isEmpty ||
        relationController.text.isEmpty ||
        phoneController.text.isEmpty) {
      return;
    }

    setState(() {
      familyMembers.add({
        'name': nameController.text,
        'relation': relationController.text,
        'phone': phoneController.text,
      });

      nameController.clear();
      relationController.clear();
      phoneController.clear();

      saveFamilyMembers();
    });
  }

  Future<void> saveFamilyMembers() async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedData = jsonEncode(familyMembers);

    await prefs.setString('family_members', encodedData);
  }

  Future<void> loadFamilyMembers() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString('family_members');

    if (data != null) {
      final List<dynamic> decodedData = jsonDecode(data);

      setState(() {
        familyMembers.clear();

        familyMembers.addAll(
          decodedData.map((item) {
            return {
              'name': item['name'].toString(),
              'relation': item['relation'].toString(),
              'phone': item['phone']?.toString() ?? '',
            };
          }),
        );
      });
    }
  }

  Widget buildFamilyCard({
    required String name,
    required String relation,
    required IconData icon,
    required Color color,
    required VoidCallback onDelete,
    required String phone,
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

        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,

              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),

              child: Icon(icon, size: 38, color: color),
            ),

            const SizedBox(width: 20),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    relation,
                    style: const TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ],
              ),
            ),

            Row(
              children: [
                IconButton(
                  onPressed: () {
                    callFamilyMember(phone);
                  },

                  icon: Icon(Icons.call, color: color, size: 32),
                ),

                IconButton(
                  onPressed: onDelete,

                  icon: const Icon(Icons.delete, color: Colors.red),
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
        title: const Text('Familia'),
        centerTitle: true,
        backgroundColor: Colors.orange,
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
                  'Tus familiares 💙',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Mantente conectado con las personas que más quieres.',
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: nameController,

                  decoration: InputDecoration(
                    hintText: 'Nombre del familiar',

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
                  controller: relationController,

                  decoration: InputDecoration(
                    hintText: 'Parentesco',

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                TextField(
                  controller: phoneController,

                  keyboardType: TextInputType.phone,

                  decoration: InputDecoration(
                    hintText: 'Número telefónico',

                    filled: true,

                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton.icon(
                    onPressed: addFamilyMember,

                    icon: const Icon(Icons.add),

                    label: const Text(
                      'Agregar familiar',
                      style: TextStyle(fontSize: 18),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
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

                  itemCount: familyMembers.length,

                  itemBuilder: (context, index) {
                    final member = familyMembers[index];

                    return buildFamilyCard(
                      name: member['name']!,

                      relation: member['relation']!,

                      phone: member['phone'] ?? '',
                      icon: Icons.person,

                      color: Colors.orange,

                      onDelete: () {
                        setState(() {
                          familyMembers.removeAt(index);

                          saveFamilyMembers();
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
