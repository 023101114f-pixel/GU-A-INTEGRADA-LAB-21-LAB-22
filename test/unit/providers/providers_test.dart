import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas/core/di/injection_container.dart';
import 'package:artesanias_andinas/core/errors/failures.dart';

import 'package:artesanias_andinas/features/products/presentation/controllers/product_controller.dart';
import 'package:artesanias_andinas/features/products/domain/entities/product_entity.dart';

import 'package:artesanias_andinas/features/ai_chat/presentation/controllers/chat_controller.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/get_chat_history_usecase.dart';

import 'package:artesanias_andinas/features/vision_analysis/presentation/controllers/vision_controller.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/ask_about_image_usecase.dart';

import '../../helpers/mock_classes.dart';

// Helper para crear un ProviderContainer aislado por test, con auto-dispose
ProviderContainer makeContainer({
  List<Override> overrides = const [],
}) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

void main() {
  late MockAiChatRepository mockChatRepo;

  setUp(() {
    mockChatRepo = MockAiChatRepository();
  });

  // ═══════════════════════════════════════════════════════
  // SELECTED CATEGORY
  // ═══════════════════════════════════════════════════════

  group('selectedCategoryProvider', () {
    test('G4-T1: valor inicial es null', () {
      final container = makeContainer();

      expect(container.read(selectedCategoryProvider), isNull);
    });

    test('G4-T2: actualiza correctamente', () {
      final container = makeContainer();

      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;

      expect(
        container.read(selectedCategoryProvider),
        ProductCategory.textiles,
      );
    });

    test('G4-T3: limpiar filtro', () {
      final container = makeContainer();

      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;

      container.read(selectedCategoryProvider.notifier).state = null;

      expect(container.read(selectedCategoryProvider), isNull);
    });
  });

  // ═══════════════════════════════════════════════════════
  // CHAT PROVIDER
  // ═══════════════════════════════════════════════════════
  // ChatNotifier resuelve sus dependencias con GetIt (sl<...>()), no con
  // un provider de Riverpod para el repositorio. Por eso el mock se
  // registra en `sl`, no en `overrides` de ProviderContainer.

  group('chatProvider', () {
    setUp(() {
      if (sl.isRegistered<AiChatRepository>()) {
        sl.unregister<AiChatRepository>();
      }
      if (sl.isRegistered<SendMessageStreamingUseCase>()) {
        sl.unregister<SendMessageStreamingUseCase>();
      }
      if (sl.isRegistered<GetChatHistoryUseCase>()) {
        sl.unregister<GetChatHistoryUseCase>();
      }

      sl.registerLazySingleton<AiChatRepository>(() => mockChatRepo);

      sl.registerFactory<SendMessageStreamingUseCase>(
        () => SendMessageStreamingUseCase(sl<AiChatRepository>()),
      );
      sl.registerFactory<GetChatHistoryUseCase>(
        () => GetChatHistoryUseCase(sl<AiChatRepository>()),
      );
    });

    tearDown(() {
      sl.unregister<AiChatRepository>();
      sl.unregister<SendMessageStreamingUseCase>();
      sl.unregister<GetChatHistoryUseCase>();
    });

    test('G4-T4: estado inicial correcto', () {
      final container = makeContainer();

      final state = container.read(chatProvider);

      expect(state.messages, isEmpty);
      expect(state.isLoading, isFalse);
    });

    test('G4-T5: sendMessage agrega mensajes', () async {
      when(() => mockChatRepo.sendMessageStreaming(
            message: any(named: "message"),
            productContext: any(named: "productContext"),
          )).thenAnswer(
        (_) => Stream.value(const Right('Respuesta')),
      );

      final container = makeContainer();

      await container.read(chatProvider.notifier).sendMessage(
            text: 'Hola',
          );

      final state = container.read(chatProvider);

      expect(state.messages.length, 2);
      expect(state.messages.first.role, MessageRole.user);
      expect(state.messages.last.role, MessageRole.model);
    });

    test('G4-T6: maneja error correctamente', () async {
      when(() => mockChatRepo.sendMessageStreaming(
            message: any(named: "message"),
            productContext: any(named: "productContext"),
          )).thenAnswer(
        (_) => Stream.value(
          const Left(ServerFailure(message: 'Error')),
        ),
      );

      final container = makeContainer();

      await container.read(chatProvider.notifier).sendMessage(
            text: 'test',
          );

      final state = container.read(chatProvider);

      expect(state.error, isNotNull);
    });
  });

  // ═══════════════════════════════════════════════════════
  // VISION PROVIDER
  // ═══════════════════════════════════════════════════════
  // Mismo patrón: VisionNotifier también resuelve sus use cases con
  // sl<...>(), así que registramos el mock del repositorio ahí.

  group('visionProvider', () {
    late MockImageAnalysisRepository mockVisionRepo;

    setUp(() {
      mockVisionRepo = MockImageAnalysisRepository();

      if (sl.isRegistered<ImageAnalysisRepository>()) {
        sl.unregister<ImageAnalysisRepository>();
      }
      if (sl.isRegistered<AnalyzeImageUseCase>()) {
        sl.unregister<AnalyzeImageUseCase>();
      }
      if (sl.isRegistered<AskAboutImageUseCase>()) {
        sl.unregister<AskAboutImageUseCase>();
      }

      sl.registerLazySingleton<ImageAnalysisRepository>(() => mockVisionRepo);

      sl.registerFactory<AnalyzeImageUseCase>(
        () => AnalyzeImageUseCase(sl<ImageAnalysisRepository>()),
      );
      sl.registerFactory<AskAboutImageUseCase>(
        () => AskAboutImageUseCase(sl<ImageAnalysisRepository>()),
      );
    });

    tearDown(() {
      sl.unregister<ImageAnalysisRepository>();
      sl.unregister<AnalyzeImageUseCase>();
      sl.unregister<AskAboutImageUseCase>();
    });

    test('G4-T7: estado inicial correcto', () {
      final container = makeContainer();

      final state = container.read(visionProvider);

      expect(state.isAnalyzing, isFalse);
      expect(state.analysis, isNull);
    });
  });
}
