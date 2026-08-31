import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class AiService {
  String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  Future<String> _sendPrompt(String systemInstruction, String userPrompt) async {
    if (_apiKey.isEmpty || _apiKey == 'your_gemini_api_key_here') {
      throw Exception('Gemini API key not set in .env file');
    }

    // Using the REST API directly with confirmed available model
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_apiKey');

    final combinedPrompt = 'SYSTEM INSTRUCTION: $systemInstruction\n\nUSER PROMPT: $userPrompt';

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': combinedPrompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      try {
        return data['candidates'][0]['content']['parts'][0]['text'].toString().trim();
      } catch (e) {
        throw Exception('Failed to parse AI response format.');
      }
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error']['message'] ?? 'AI request failed');
    }
  }

  // Generate a professional summary from basic info
  Future<String> generateSummary({
    required String name,
    required String targetRole,
    required List<String> skills,
    required List<Map<String, dynamic>> experience,
    required List<Map<String, dynamic>> education,
  }) async {
    final skillsStr = skills.join(', ');
    final expStr = experience.map((e) => '${e['title']} at ${e['company']}').join('; ');
    final eduStr = education.map((e) => '${e['degree']} from ${e['institution']}').join('; ');

    const system = '''You are a professional resume writer. 
Write a concise, 3-4 sentence professional summary for a resume.
Only use the information provided. Do not invent experience, skills, or achievements.
Write in third person. Keep it professional and honest. 
IMPORTANT: Return ONLY the summary text, without any formatting, quotes, or markdown.''';

    final user = '''Name: $name
Target Role: $targetRole
Skills: $skillsStr
Experience: ${expStr.isEmpty ? 'None provided' : expStr}
Education: ${eduStr.isEmpty ? 'None provided' : eduStr}

Write a professional summary for this person's resume.''';

    return await _sendPrompt(system, user);
  }

  // Improve a raw experience description into a professional bullet-point style
  Future<String> improveExperience({
    required String jobTitle,
    required String company,
    required String rawDescription,
  }) async {
    const system = '''You are a professional resume writer.
Improve the given experience description into professional resume bullet points.
Only improve the wording. Do not add any experience, achievements, or responsibilities that were not mentioned.
Keep it concise and use action verbs. Output 2-3 bullet points starting with "•".
IMPORTANT: Do not wrap the response in markdown, just return the raw text with bullet points.''';

    final user = '''Job Title: $jobTitle
Company: $company
Original Description: $rawDescription

Rewrite this as professional resume bullet points.''';

    return await _sendPrompt(system, user);
  }

  // Suggest skills and resume tips based on target role
  Future<Map<String, String>> getJobRoleSuggestions({
    required String targetRole,
    required List<String> currentSkills,
  }) async {
    const system = '''You are a career advisor and professional resume consultant.
Provide practical suggestions for the given job role.
Be concise and specific. Format your EXACT response like this (with no other text before or after):
SKILLS: [comma-separated list of 5-7 relevant skills]
TIPS: [2-3 short resume improvement tips as bullet points with •]''';

    final user = '''Target Role: $targetRole
Current Skills: ${currentSkills.isEmpty ? 'None listed' : currentSkills.join(', ')}

Provide suggested skills to highlight and resume tips for this role.''';

    final raw = await _sendPrompt(system, user);

    // Parse the structured response
    final skillsMatch = RegExp(r'SKILLS:\s*(.+)', caseSensitive: false).firstMatch(raw);
    final tipsMatch = RegExp(r'TIPS:\s*([\s\S]+)', caseSensitive: false).firstMatch(raw);

    return {
      'skills': skillsMatch?.group(1)?.trim() ?? 'Could not parse skills. Try again.',
      'tips': tipsMatch?.group(1)?.trim() ?? 'Could not parse tips. Try again.',
    };
  }
}
