import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:geolocator/geolocator.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> callEmergency() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '911');

    await launchUrl(phoneUri);
  }

  // Envía ubicación actual mediante WhatsApp al cuidador
  Future<void> contactCaregiver() async {
    LocationPermission permission;

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition();

    final String message =
        '''

Necesito ayuda 🚨

Mi ubicación:
https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}

''';

    final Uri whatsappUri = Uri.parse(
      'https://wa.me/523338428692?text=${Uri.encodeComponent(message)}',
    );

    await launchUrl(whatsappUri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Emergencia'),

        centerTitle: true,

        backgroundColor: Colors.red,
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
                  'Centro de emergencia 🚨',

                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Solicita ayuda rápidamente en caso de emergencia.',

                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,

                  height: 80,

                  child: ElevatedButton.icon(
                    onPressed: callEmergency,

                    icon: const Icon(Icons.phone_in_talk, size: 34),

                    label: const Text(
                      'Llamar ayuda',

                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,

                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,

                  height: 80,

                  child: ElevatedButton.icon(
                    onPressed: contactCaregiver,

                    icon: const Icon(Icons.family_restroom, size: 34),

                    label: const Text(
                      'Contactar cuidador',

                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,

                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
