import 'dart:convert';
import 'package:flutter_gemma/flutter_gemma.dart';
import '../../ai_skills/skill.dart';

const _summarizationSchema = {
  'name': 'summarize_text',
  'description': 'Generate a concise summary with key points',
  'parameters': {
    'type': 'object',
    'properties': {
      'summary': {
        'type': 'string',
        'description': 'The generated summary',
      },
      'word_count': {
        'type': 'integer',
        'description': 'Word count of the summary',
      },
      'key_points': {
        'type': 'array',
        'description': 'Key points extracted from the text',
        'items': {'type': 'string'},
      },
    },
    'required': ['summary', 'word_count'],
  },
};

class SummarizationResult extends SkillResult {
  final String summary;
  final int wordCount;
  final List<String> keyPoints;

  SummarizationResult.success({
    required this.summary,
    required this.wordCount,
    required this.keyPoints,
  }) : super._();

  SummarizationResult.error(String message)
      : summary = '',
        wordCount = 0,
        keyPoints = [],
        super._();

  @override
  bool get success => summary.isNotEmpty;

  @override
  String? get errorMessage => summary.isEmpty ? 'Summarization failed' : null;
}

class SummarizationSkill extends Skill {
  @override
  String get id => 'summarization';

  @override
  String get name => 'Summarizer';

  @override
  String get description => 'Generate concise summaries with key points';

  @override
  String get systemInstruction => '''
You are an expert at text summarization. Create accurate, concise summaries that:
- Capture main ideas and key information
- Maintain original meaning and context
- Extract 3-5 key points when appropriate
- Use clear, accessible language

Always use the summarize_text function for your response.
''';

  @override
  Map<String, dynamic>? get functionSchema => _summarizationSchema;

  @override
  String buildPrompt(SkillInput input) {
    final maxLength = input.extra?['max_length'] ?? 'short';
    return 'Summarize the following text ($maxLength summary):\n\n${input.text}\n\nUse the summarize_text function.';
  }

  @override
  SkillResult parseResult(FunctionCall functionCall) {
    try {
      final args = jsonDecode(functionCall.argumentsText) as Map<String, dynamic>;
      return SummarizationResult.success(
        summary: args['summary'] as String,
        wordCount: args['word_count'] as int,
        keyPoints: (args['key_points'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
    } catch (e) {
      return SummarizationResult.error('Parse error: $e');
    }
  }
}
