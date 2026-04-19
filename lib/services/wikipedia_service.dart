import 'dart:convert';
import 'package:http/http.dart' as http;

class WikipediaService {
  static Future<String?> fetchPlantImageUrl(String query) async {
    try {
      final encodedQuery = Uri.encodeComponent(query.trim());
      // Use the Action API with generator=search to get the exact thumbnail of the best fuzzy match
      final url = Uri.parse('https://en.wikipedia.org/w/api.php?action=query&generator=search&gsrsearch=$encodedQuery&gsrlimit=1&prop=pageimages&pithumbsize=400&format=json&origin=*');
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data.containsKey('query') && data['query'].containsKey('pages')) {
          final pages = data['query']['pages'] as Map<String, dynamic>;
          if (pages.isNotEmpty) {
            final page = pages.values.first;
            if (page.containsKey('thumbnail') && page['thumbnail'].containsKey('source')) {
              return page['thumbnail']['source'] as String;
            }
          }
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
