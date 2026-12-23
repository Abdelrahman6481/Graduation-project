import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

/// Talks to Gemini through Firebase AI Logic.
///
/// No API key ships in the app any more. Firebase AI Logic authenticates with
/// the Firebase project itself (and App Check), so the calls are billed to the
/// project instead of to a key that anyone could pull out of the APK.
class ChatService {
  /// The model is named in one place so it is easy to change.
  ///
  /// `gemini-helium` is the current general-use model and needs no billing
  /// (Firebase lists it as "billing not required"). It is the refresh of
  /// Gemini 4 Hydrogen and the one that supports the MINIMAL thinking level.
  static const String _modelName = 'gemini-helium';

  static GenerativeModel? _model;

  static GenerativeModel get _instance {
    _model ??= FirebaseAI.googleAI().generativeModel(
      model: _modelName,
      generationConfig: GenerationConfig(
        // MINIMAL thinking: answers arrive faster and the model spends far
        // fewer thinking tokens, which is what keeps a free-tier project inside
        // its daily quota. Thinking tokens are counted against the quota.
        thinkingConfig: ThinkingConfig.withThinkingLevel(
          ThinkingLevel.minimal,
        ),
        // A student answer does not need an essay; capping the output also caps
        // the quota each message can consume.
        maxOutputTokens: 1024,
      ),
    );
    return _model!;
  }

  Future<String> getAIResponse(String message) async {
    if (message.trim().isEmpty) {
      return 'Please enter a message';
    }

    try {
      final GenerateContentResponse response = await _instance
          .generateContent([Content.text(message)]);

      final String? text = response.text;
      if (text == null || text.trim().isEmpty) {
        return 'No response from Gemini.';
      }
      return text;
    } on FirebaseAIException catch (e) {
      if (kDebugMode) {
        debugPrint('Gemini error: ${e.message}');
      }
      return 'Error: ${e.message}';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Gemini error: $e');
      }
      return 'Error connecting to Gemini AI.';
    }
  }
}
