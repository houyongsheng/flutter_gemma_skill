# Flutter Gemma Skill Development

Guide for building reusable AI capabilities on top of `flutter_gemma`.

## What is a Skill?

A **Skill** is a self-contained AI capability package containing:
- **System Instruction** - How the model should behave
- **Function Schema** - JSON Schema for structured output
- **Result Parser** - Converts model output to typed results
- **Prompt Builder** - Constructs user input into model prompts

## Why Skills?

```dart
// ❌ Direct calls - repetitive boilerplate
final session = await model.createSession(tools: [myTool]);
await session.addQueryChunk(Message.text(text: 'translate to French', isUser: true));
// ... parse JSON manually ...

// ✅ Using Skill - clean, reusable
final translationSkill = TranslationSkill();
final result = await translationSkill.execute(model, text: 'Hello');
```

## Architecture

```
my_ai_skills/
├── lib/
│   ├── skill.dart                    # Skill base class & interfaces
│   ├── skill_result.dart             # Result types (immutable)
│   ├── skill_engine.dart             # Execution engine
│   └── features/
│       ├── translation/
│       │   ├── translation_skill.dart
│       │   ├── translation_schema.dart
│       │   └── translation_result.dart
│       └── summarization/
│           ├── summarization_skill.dart
│           ├── summarization_schema.dart
│           └── summarization_result.dart
```

## Built-in Skill Templates

### Translation
- System instruction for accurate translation
- Function schema for translated_text, source_language, target_language
- Supports 140+ languages

### Summarization
- Function schema with summary, word_count, key_points
- Configurable summary length

### Classification
- Function schema with category, confidence, reasoning
- Perfect for sentiment analysis, content categorization

### Question Answering
- Function schema with answer, confidence, supporting_text
- Context-aware responses

## Creating a Skill

### 1. Define Result Types

```dart
abstract class SkillResult {
  bool get success;
  String? get errorMessage;
}

class TranslationResult extends SkillResult {
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;

  TranslationResult.success({...}) : success = true;
  TranslationResult.error(String message) : success = false;
}
```

### 2. Define Function Schema

```dart
const translationFunctionSchema = {
  'name': 'translate_text',
  'parameters': {
    'properties': {
      'translated_text': {'type': 'string', 'description': 'The translated text'},
      'source_language': {'type': 'string'},
      'target_language': {'type': 'string'},
    },
    'required': ['translated_text', 'source_language', 'target_language'],
  },
};
```

### 3. Implement Skill Class

```dart
class TranslationSkill extends Skill {
  @override
  String get id => 'translation';
  @override
  String get systemInstruction => 'You are an expert translator...';
  @override
  Map<String, dynamic>? get functionSchema => translationFunctionSchema;
  @override
  SkillResult parseResult(FunctionCall functionCall) {...}
  @override
  String buildPrompt(SkillInput input) {...}
}
```

## Publishing

```yaml
# pubspec.yaml
name: my_ai_skills
description: Reusable AI skills powered by flutter_gemma
version: 0.1.0

dependencies:
  flutter_gemma: ^0.13.2
  flutter:
    sdk: flutter
```

## Claude Code Users

Copy to your skills directory:
```bash
cp -r flutter-gemma-skill ~/.claude/skills/
```

The skill activates when you mention: "build AI capability", "function calling", "Gemma skill development", "reusable AI"
