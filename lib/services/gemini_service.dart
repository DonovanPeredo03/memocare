import 'dart:convert';

import 'package:http/http.dart' as http;

class GeminiService {
  static const String apiKey = 'AIzaSyCFsnQAptdg_J12lRNVthdhzoezFFGxv7Y';

  static Future<String> generateResponse(
    String prompt,

    List<Map<String, String>> medications,

    List<Map<String, String>> familyMembers,
  ) async {
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    final response = await http.post(
      url,

      headers: {'Content-Type': 'application/json'},

      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {
                "text":
                    '''

Eres MemoCare, un asistente amigable para adultos mayores con Alzheimer.

Habla simple, claro y con paciencia.

Ayuda con medicamentos, familiares, emergencias y conversación casual.

No inventes diagnósticos médicos.

Medicamentos registrados:
$medications

Familiares registrados:
$familyMembers

Pregunta del usuario:
$prompt

''',
              },
            ],
          },
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      print(response.body);

      return 'Error al conectar con Gemini';
    }
  }
}
