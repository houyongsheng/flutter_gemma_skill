import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/gemma_repository.dart';
import '../../domain/summarization_skill.dart';

@riverpod
class SummarizationNotifier extends _$SummarizationNotifier {
  @override
  AsyncValue<SummarizationResult?> build() => const AsyncValue.data(null);

  Future<void> summarize(String text, {String maxLength = 'short'}) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final engine = ref.read(skillEngineProvider);
      final skill = SummarizationSkill();

      return await engine.execute(
        skill: skill,
        input: text,
        extra: {'max_length': maxLength},
      ) as SummarizationResult;
    });
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}
