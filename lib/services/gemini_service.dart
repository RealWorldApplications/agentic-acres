import 'dart:typed_data';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiVisionService {
  late final GenerativeModel _model;

  GeminiVisionService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('No GEMINI_API_KEY set in .env file');
    }
    _model = GenerativeModel(
      model: 'gemini-3.1-flash-lite-preview',
      apiKey: apiKey,
    );
  }

  Future<String> analyzeSiteAndDesignGuild(
    Uint8List imageBytes,
    String locationContext,
    String envContext,
  ) async {
    final prompt = '''
You are a Master Permaculture Designer and expert botanist. 
I am providing you with a photo of my planting site and my location: $locationContext.

Here is the hyper-local environmental data: $envContext. If the data is unavailable or a default, ignore it and use your own geographic knowledge to determine the Plant Hardiness Zone.

Analyze the site and climate and build a companion plant guild. 
YOU MUST RETURN ONLY RAW VALID JSON WITHOUT ANY MARKDOWN FORMATTING OR BACKTICKS. Do not include ```json.

Use this exact JSON schema:
{
  "site_context": {
    "hardiness_zone": "String (e.g. Zone 9b)",
    "soil_assessment": "String",
    "sun_exposure": "String",
    "indicator_plants": "String"
  },
  "guild": {
    "canopy": {"name": "String", "reason": "String"},
    "nitrogen_fixers": [{"name": "String", "reason": "String"}],
    "dynamic_accumulators": [{"name": "String", "reason": "String"}],
    "ground_cover": [{"name": "String", "reason": "String"}]
  }
}
''';

    final imagePart = DataPart('image/jpeg', imageBytes);

    final content = [
      Content.multi([TextPart(prompt), imagePart]),
    ];

    try {
      final response = await _model.generateContent(content);
      return response.text ?? "Unable to generate analysis. Please try again.";
    } catch (e) {
      throw Exception('Failed to communicate with Gemini: \$e');
    }
  }
}
