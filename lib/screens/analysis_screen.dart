import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../services/gemini_service.dart';
import '../services/environment_service.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isAnalyzing = true;
  String _statusMessage = "Analyzing soil composition and site conditions...";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startAnalysis();
  }

  Future<void> _startAnalysis() async {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args == null) return;

    final imageBytes = args['image'] as Uint8List;
    final location = args['location'] as String;

    try {
      final envService = EnvironmentDataService();
      final geminiService = GeminiVisionService();

      setState(
        () => _statusMessage = "Fetching hyperlocal environmental data...",
      );

      final envContext = await envService.fetchEnvironmentalContext(location);

      setState(
        () => _statusMessage =
            "Identifying indicator plants and mapping guilds...",
      );

      final resultText = await geminiService.analyzeSiteAndDesignGuild(
        imageBytes,
        location,
        envContext,
      );

      // Clean potential markdown wrapped JSON
      final cleanJson = resultText
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final Map<String, dynamic> resultData = jsonDecode(cleanJson);

      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/results',
          arguments: resultData,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _statusMessage = "Error: ${e.toString()}";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFF0F1C12), const Color(0xFF335E3D)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isAnalyzing) ...[
                  const CircularProgressIndicator(
                    strokeWidth: 6,
                    color: Color(0xFFA5D6A7),
                  ),
                  const SizedBox(height: 48),
                ],
                Text(
                  _statusMessage,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                if (!_isAnalyzing) ...[
                  const SizedBox(height: 32),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
