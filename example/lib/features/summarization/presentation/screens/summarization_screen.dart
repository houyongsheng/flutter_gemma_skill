import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/summarization_providers.dart';

class SummarizationScreen extends ConsumerStatefulWidget {
  const SummarizationScreen({super.key});

  @override
  ConsumerState<SummarizationScreen> createState() => _SummarizationScreenState();
}

class _SummarizationScreenState extends ConsumerState<SummarizationScreen> {
  final _controller = TextEditingController();
  String _maxLength = 'short';

  static const _lengthOptions = {
    'short': 'Short (1-2 sentences)',
    'medium': 'Medium (paragraph)',
    'long': 'Long (detailed)',
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summarizationState = ref.watch(summarizationNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Summarization'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              ref.read(summarizationNotifierProvider.notifier.clear();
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
            // Length selector
            DropdownButtonFormField<String>(
              value: _maxLength,
              decoration: const InputDecoration(
                labelText: 'Summary Length',
                border: OutlineInputBorder(),
              ),
              items: _lengthOptions.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _maxLength = value);
              },
            ),
            const SizedBox(height: 16),

            // Input text
            TextField(
              controller: _controller,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Enter text to summarize...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Summarize button
            ElevatedButton(
              onPressed: summarizationState.isLoading
                  ? null
                  : () => _summarize(),
              child: summarizationState.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Summarize'),
            ),
            const SizedBox(height: 24),

            // Result
            summarizationState.when(
              data: (result) {
                if (result == null) return const SizedBox.shrink();
                if (!result.success) {
                  return _ResultCard(
                    title: 'Error',
                    content: result.errorMessage ?? 'Summarization failed',
                    isError: true,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ResultCard(
                      title: 'Summary',
                      content: result.summary,
                      subtitle: '${result.wordCount} words',
                    ),
                    if (result.keyPoints.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _KeyPointsCard(points: result.keyPoints),
                    ],
                  ],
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

  void _summarize() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    ref
        .read(summarizationNotifierProvider.notifier)
        .summarize(text, maxLength: _maxLength);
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
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(content),
          ],
        ),
      ),
    );
  }
}

class _KeyPointsCard extends StatelessWidget {
  final List<String> points;

  const _KeyPointsCard({required this.points});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Points',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...points.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(point)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
