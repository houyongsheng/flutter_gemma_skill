# Flutter Gemma Scaffold

A complete scaffold guide for integrating Gemma 4 on-device AI into Flutter projects.

## Capabilities

1. **Create new** Flutter project with Gemma integration from scratch
2. **Add Gemma** to existing Flutter project
3. **Configure platforms** (iOS, Android, Web, Desktop)

## Features

- **Multi-platform Support**: iOS, Android, Web, Desktop
- **GPU Acceleration**: Metal (iOS), Vulkan/OpenCL (Android), WebGPU (Web)
- **Function Calling**: Structured JSON output via Tool.fromJsonSchema
- **Multimodal**: Image understanding support
- **Streaming**: Real-time token-by-token response display
- **Thinking Mode**: Gemma 4's reasoning capabilities

## Recommended Models

| Model | Size | Memory | Best For |
|-------|------|--------|----------|
| Gemma 4 E2B Q4_K_M | ~3.5GB | <1.5GB | General purpose, balance of quality and performance |
| Gemma 4 E4B Q4_K_M | ~6.5GB | <2.5GB | Stronger reasoning |
| FunctionGemma 270M | ~284MB | <300MB | Function calling only, lightweight |

## Quick Start

```bash
# Add dependencies
flutter pub add flutter_gemma flutter_riverpod go_router

# Initialize Gemma
await FlutterGemma.initialize();

# Create session and chat
final model = await FlutterGemma.getActiveModel(maxTokens: 2048);
final session = await model.createSession();
await session.addQueryChunk(Message.text(text: prompt, isUser: true));

for (final event in session.getResponseStream()) {
  if (event is TextResponse) {
    print(event.text);
  }
}
```

## Platform Configuration

### iOS
```ruby
platform :ios, '16.0'
use_frameworks! :linkage => :static
```

### Android
```kotlin
defaultConfig {
    minSdk = 24  // Android 7.0+
}
```

### Web
Add MediaPipe script to `web/index.html`:
```html
<script type="module">
  import { FilesetResolver, LlmInference } from 'https://cdn.jsdelivr.net/npm/@mediapipe/tasks-genai@0.10.27';
  window.FilesetResolver = FilesetResolver;
  window.LlmInference = LlmInference;
</script>
```

## Complete Example

See [SKILL.md](SKILL.md) for a full chat application with:
- Riverpod 2.0 state management
- Feature-based project structure
- Streaming responses
- Proper error handling

## Claude Code Users

Copy to your skills directory:
```bash
cp -r flutter-gemma-scaffold ~/.claude/skills/
```

The skill activates when you mention: "integrate Gemma", "on-device LLM", "flutter_gemma", "local AI model"
