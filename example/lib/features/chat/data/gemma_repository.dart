import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import '../../ai_skills/skill_engine.dart';

// Inference model provider
final inferenceModelProvider = FutureProvider<InferenceModel>((ref) async {
  return await FlutterGemma.getActiveModel(
    maxTokens: 2048,
    preferredBackend: PreferredBackend.gpu,
  );
});

// Skill engine provider
final skillEngineProvider = Provider<SkillEngine>((ref) {
  final engine = SkillEngine();
  final modelAsync = ref.watch(inferenceModelProvider);
  modelAsync.whenData((model) => engine.setModel(model));
  return engine;
});

// Model status provider
final modelStatusProvider = Provider<ModelStatus>((ref) {
  final modelAsync = ref.watch(inferenceModelProvider);
  return modelAsync.when(
    data: (_) => ModelStatus.ready,
    loading: () => ModelStatus.loading,
    error: (_, __) => ModelStatus.error,
  );
});

enum ModelStatus { loading, ready, error }
