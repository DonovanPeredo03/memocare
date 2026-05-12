import 'package:flutter/material.dart';
import 'memory_game_screen.dart';
import 'memorama_screen.dart';
import 'routine_screen.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  Widget buildGameCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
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

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius: BorderRadius.circular(28),

          onTap: onTap,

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
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(Icons.arrow_forward_ios, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Juegos Cognitivos'),
        centerTitle: true,
        backgroundColor: Colors.purple,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 10),

              const Text(
                'Entrena tu memoria 🧠',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                'Ejercicios para estimular la memoria y la atención.',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),

              const SizedBox(height: 30),

              Expanded(
                child: ListView(
                  children: [
                    buildGameCard(
                      title: 'Memorama',
                      description: 'Encuentra las parejas correctas.',
                      icon: Icons.grid_view_rounded,
                      color: Colors.purple,
                      onTap: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const MemoramaScreen(),
                          ),
                        );
                      },
                    ),

                    buildGameCard(
                      title: 'Familia',
                      description: 'Relaciona nombres y familiares.',
                      icon: Icons.family_restroom,
                      color: Colors.orange,

                      onTap: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const MemoryGameScreen(),
                          ),
                        );
                      },
                    ),

                    buildGameCard(
                      title: 'Rutinas',
                      description: 'Ordena actividades del día.',
                      icon: Icons.schedule,
                      color: Colors.blue,

                      onTap: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const RoutineScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
