import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/translation_providers.dart';

class TranslationScreen extends ConsumerStatefulWidget {
  const TranslationScreen({super.key});

  @override
  ConsumerState<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends ConsumerState<TranslationScreen> {
  final _controller = TextEditingController();
  String _targetLang = 'Spanish';
  String _sourceLang = 'English';

  static const _languages = [
    'Spanish',
    'French',
    'German',
    'Chinese',
    'Japanese',
    'Korean',
    'Portuguese',
    'Italian',
    'Russian',
    'Arabic',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final translationState = ref.watch(translationNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Translation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              ref.read(translationNotifierProvider.notifier.clear();
              _controller.clear();
            },
            tooltip: 'Clear',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Source language selector
            DropdownButtonFormField<String>(
              value: _sourceLang,
              decoration: const InputDecoration(
                labelText: 'From',
                border: OutlineInputBorder(),
              ),
              items: _languages
                  .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _sourceLang = value);
              },
            ),
            const SizedBox(height: 16),

            // Input text
            TextField(
              controller: _controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Enter text to translate...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Target language selector
            DropdownButtonFormField<String>(
              value: _targetLang,
              decoration: const InputDecoration(
                labelText: 'To',
                border: OutlineInputBorder(),
              ),
              items: _languages
                  .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _targetLang = value);
              },
            ),
            const SizedBox(height: 16),

            // Translate button
            ElevatedButton(
              onPressed: translationState.isLoading
                  ? null
                  : () => _translate(),
              child: translationState.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Translate'),
            ),
            const SizedBox(height: 24),

            // Result
            translationState.when(
              data: (result) {
                if (result == null) return const SizedBox.shrink();
                if (!result.success) {
                  return _ResultCard(
                    title: 'Error',
                    content: result.errorMessage ?? 'Translation failed',
                    isError: true,
                  );
                }
                return _ResultCard(
                  title: 'Translation (${result.targetLanguage})',
                  content: result.translatedText,
                  subtitle: 'From ${result.sourceLanguage}',
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => _ResultCard(
                title: 'Error',
                content: err.toString(),
                isError: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _translate() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    ref
        .read(translationNotifierProvider.notifier)
        .translate(text, _targetLang, sourceLang: _sourceLang);
  }
}

class _ResultCard extends StatelessWidget {
  final String title;
  final String content;
  final String? subtitle;
  final bool isError;

  const _ResultCard({
    required this.title,
    required this.content,
    this.subtitle,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isError ? Theme.of(context).colorScheme.errorContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (!isError)
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      // Copy to clipboard would go here
                    },
                    tooltip: 'Copy',
                  ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
              ),
            ],
            const SizedBox(height: 8),
            Text(content),
          ],
        ),
      ),
    );
  }
}
