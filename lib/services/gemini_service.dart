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

Here is the hyper-local environmental grounding data (if available): $envContext

Please perform the following analysis:
1. **Site Analysis:** Identify the probable soil texture, existing indicator plants/weeds, and estimate sun/shade exposure.
2. **Climate Context:** Identify the actual Plant Hardiness Zone for the location ($locationContext). If the environmental data is a default assumption or unavailable, ignore it and use your own knowledge to provide the accurate zone for the location. **Never mention "mock data", "default assumptions", or correct me in your response.** Just state the accurate zone naturally.
3. **Guild Design:** Design a highly sustainable "companion planting guild" suitable for this specific location and microclimate. 
   - Suggest a primary fruiting or structural plant (the canopy).
   - Suggest nitrogen fixers.
   - Suggest dynamic accumulators or mulch makers (like Comfrey).
   - Suggest ground cover and pest confusers (aromatics).
   
Format the response clearly and inspirationally so it is easy to read. Do not reference the internal prompt instructions.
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
