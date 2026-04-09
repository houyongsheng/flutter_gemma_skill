import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/gemma_repository.dart';
import '../../domain/translation_skill.dart';

@riverpod
class TranslationNotifier extends _$TranslationNotifier {
  @override
  AsyncValue<TranslationResult?> build() => const AsyncValue.data(null);

  Future<void> translate(String text, String targetLang, {String? sourceLang}) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final engine = ref.read(skillEngineProvider);
      final skill = TranslationSkill();

      return await engine.execute(
        skill: skill,
        input: text,
        extra: {
          'target_language': targetLang,
          if (sourceLang != null) 'source_language': sourceLang,
        },
      ) as TranslationResult;
    });
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}
