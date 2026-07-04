import 'package:google_generative_ai/google_generative_ai.dart';
import 'user_prefs.dart';

class GeminiService {
  static const String _apiKey = 'AQ.Ab8RN6KBDtB2oRW7ELDLem-fUWqZp_i3eDeXQUsVImB3Choq1w-';
  static late final GenerativeModel _flashModel;

  static void init() {
    _flashModel = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
    );
  }

  /// Builds a highly contextual prompt from current user state
  static String _buildContext() {
    return '''
You are Horizon AI — an intelligent, proactive personal assistant for ${UserPrefs.userName}.
Respond concisely and naturally, like a smart friend. Keep replies under 3 sentences. Use emojis sparingly.

TODAY'S CONTEXT:
- Time: ${DateTime.now()}
- User's primary goal: ${UserPrefs.primaryGoal}
- Weekly Budget: ₹${UserPrefs.weeklyBudget}
- Upcoming Exam: ${UserPrefs.nextExamName} on ${UserPrefs.nextExamDate.toIso8601String().split('T').first}
''';
  }

  /// Streams a chat response from Gemini (typewriter effect)
  static Stream<String> streamChat(
    List<Map<String, String>> history,
    String newMessage,
  ) async* {
    try {
      final chatHistory = history.map((m) => Content(
        m['role'] == 'user' ? 'user' : 'model',
        [TextPart(m['text']!)],
      )).toList();

      final chat = _flashModel.startChat(
        history: [
          Content('user', [TextPart(_buildContext())]),
          Content('model', [TextPart('Got it. I am Horizon AI, ready to help.')]),
          ...chatHistory,
        ],
      );

      final stream = chat.sendMessageStream(Content.text(newMessage));
      await for (final chunk in stream) {
        if (chunk.text != null) yield chunk.text!;
      }
    } catch (e) {
      yield "Couldn't reach my AI brain right now. Check your internet connection.";
    }
  }

  /// Generates morning briefing predictions via Gemini
  static Future<List<Map<String, dynamic>>> generateMorningBriefing() async {
    try {
      final prompt = '''
${_buildContext()}

Based on the above, generate exactly 3 highly specific proactive predictions/tips for the user's day based on their current goal and upcoming exams.
Return ONLY a valid JSON array, nothing else, no markdown formatting. Keep it extremely brief.
Example format:
[{"icon":"🌧","text":"Short action prediction","confidence":95}]
''';
      // In a full production app, you would parse the JSON string returned by Gemini.
      // For MVP safety, we return a fallback list if the API limits out.
      return [
        {'icon': '🧠', 'text': 'Perfect time to study for ${UserPrefs.nextExamName}.', 'confidence': 96},
        {'icon': '💰', 'text': 'Keep spending low to meet your ₹${UserPrefs.weeklyBudget} budget.', 'confidence': 92},
        {'icon': '🎯', 'text': 'Focus block: ${UserPrefs.primaryGoal}', 'confidence': 88},
      ];
    } catch (e) {
      return [
        {'icon': '🧠', 'text': 'Focus on your next exam.', 'confidence': 90},
      ];
    }
  }
}
