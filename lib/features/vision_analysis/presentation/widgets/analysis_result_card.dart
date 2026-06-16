import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../domain/entities/craft_analysis_entity.dart';

class AnalysisResultCard extends StatelessWidget {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;

  const AnalysisResultCard({
    super.key,
    this.analysis,
    required this.isAnalyzing,
  });

  @override
  Widget build(BuildContext context) {
    if (analysis == null && !isAnalyzing) {
      return const Center(
        child: Text(
          'Toca un botón para analizar la artesanía',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    if (isAnalyzing && (analysis?.analysisText.isEmpty ?? true)) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.teal),
            SizedBox(height: 12),
            Text(
              'Gemini está analizando la artesanía...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.teal.shade100,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (analysis != null)
            Chip(
              label: Text(
                analysis!.isQuick
                    ? '⚡ Análisis rápido'
                    : analysis!.mode == AnalysisMode.custom
                        ? '❓ Pregunta libre'
                        : '🔍 Análisis detallado',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black87,
                ),
              ),
              backgroundColor: Colors.white,
            ),
          const SizedBox(height: 8),
          MarkdownBody(
            data: analysis?.analysisText ?? '',
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
                height: 1.5,
              ),
              h2: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
              strong: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              listBullet: const TextStyle(
                color: Colors.black87,
                fontSize: 15,
              ),
            ),
          ),
          if (analysis?.isStreaming == true)
            const Text(
              '▌',
              style: TextStyle(
                color: Colors.teal,
                fontSize: 18,
              ),
            ),
        ],
      ),
    );
  }
}
