import 'package:flutter/material.dart';
import '../services/wikipedia_service.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? data =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (data == null) {
      return const Scaffold(
        body: Center(child: Text("Error: No data provided.")),
      );
    }

    final siteContext = data['site_context'] ?? {};
    final guild = data['guild'] ?? {};
    final nitrogenFixers = List<Map<String, dynamic>>.from(
      guild['nitrogen_fixers'] ?? [],
    );
    final accumulators = List<Map<String, dynamic>>.from(
      guild['dynamic_accumulators'] ?? [],
    );
    final groundCover = List<Map<String, dynamic>>.from(
      guild['ground_cover'] ?? [],
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0F1C12), const Color(0xFF335E3D)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Deep forest black/green
        appBar: AppBar(
          title: const Text(
            'Your Master Guild Design',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Row: Site Context
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _buildGlassCard(
                          context,
                          title: 'Climate & Hardiness',
                          icon: Icons.thermostat,
                          child: Text(
                            siteContext['hardiness_zone'] ?? 'Unknown',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  color: const Color(0xFFA5D6A7),
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 3,
                        child: _buildGlassCard(
                          context,
                          title: 'Site Assessment',
                          icon: Icons.landscape,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildContextRow(
                                'Soil',
                                siteContext['soil_assessment'],
                              ),
                              _buildContextRow(
                                'Sun',
                                siteContext['sun_exposure'],
                              ),
                              _buildContextRow(
                                'Indicators',
                                siteContext['indicator_plants'],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Canopy Hero Card
                  _buildGlassCard(
                    context,
                    title: 'Canopy / Primary Focus',
                    icon: Icons.park,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPlantImage(guild['canopy']?['name'] ?? 'Apple Tree', 120),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guild['canopy']?['name'] ?? 'Apple Tree',
                                style: Theme.of(context).textTheme.headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                guild['canopy']?['reason'] ?? '',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Support Plants Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildPlantList(
                          context,
                          'Nitrogen Fixers',
                          Icons.science,
                          nitrogenFixers,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildPlantList(
                          context,
                          'Dynamic Accumulators',
                          Icons.recycling,
                          accumulators,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildPlantList(
                          context,
                          'Ground Cover',
                          Icons.grass,
                          groundCover,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Start Over'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 48,
                          vertical: 24,
                        ),
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/',
                        (route) => false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContextRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 16, color: Colors.white),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFA5D6A7),
              ),
            ),
            TextSpan(
              text: value ?? 'N/A',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantList(
    BuildContext context,
    String title,
    IconData icon,
    List<Map<String, dynamic>> plants,
  ) {
    return _buildGlassCard(
      context,
      title: title,
      icon: icon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: plants.map((plant) {
          final name = plant['name'] ?? '';
          return Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPlantImage(name, 70),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        plant['reason'] ?? '',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGlassCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFA5D6A7), size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFA5D6A7),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildPlantImage(String plantName, double size) {
    return FutureBuilder<String?>(
      future: WikipediaService.fetchPlantImageUrl(plantName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFA5D6A7))),
          );
        }
        
        final url = snapshot.data;
        if (url == null || url.isEmpty) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.yard, color: Colors.white.withValues(alpha: 0.3), size: size * 0.5),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.yard, color: Colors.white.withValues(alpha: 0.3), size: size * 0.5),
              );
            },
          ),
        );
      },
    );
  }
}
