// ============================================================================
//  test/unit/usecases/usecases_test.dart
//
//  Grupo 3: Use Cases con Mocktail (8 tests)
// ============================================================================

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/usecases/usecase.dart';

import 'package:artesanias_andinas/features/products/domain/usecases/get_products_usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/analyze_image_usecase.dart';

import '../../helpers/test_helpers.dart';
import '../../helpers/mock_classes.dart';

void main() {
  // Mocktail necesita saber qué valor "de relleno" usar cuando un parámetro
  // de un tipo personalizado se reemplaza por any() dentro de when().
  setUpAll(() {
    registerFallbackValue(AnalysisMode.quick);
    registerFallbackValue(Uint8List(0));
  });

  // ═══════════════════════════════════════════════════════════
  // GetProductsUseCase
  // ═══════════════════════════════════════════════════════════
  group('GetProductsUseCase', () {
    late MockProductRepository mockProductRepo;

    setUp(() {
      mockProductRepo = MockProductRepository();
    });

    test('G3-T1: retorna lista de productos en éxito', () async {
      when(() => mockProductRepo.getProducts())
          .thenAnswer((_) async => const Right(tProducts));

      final useCase = GetProductsUseCase(repository: mockProductRepo);
      final result = await useCase(NoParams());

      expect(result, const Right(tProducts));
      verify(() => mockProductRepo.getProducts()).called(1);
    });

    test('G3-T2: retorna Failure cuando el repositorio falla', () async {
      const failure = ServerFailure(message: 'Sin conexión');

      when(() => mockProductRepo.getProducts())
          .thenAnswer((_) async => const Left(failure));

      final useCase = GetProductsUseCase(repository: mockProductRepo);
      final result = await useCase(NoParams());

      expect(result.isLeft(), isTrue);
    });
  });

  // ═══════════════════════════════════════════════════════════
  // TakePhotoUseCase
  // ═══════════════════════════════════════════════════════════
  group('TakePhotoUseCase', () {
    late MockCameraRepository mockCameraRepo;

    setUp(() {
      mockCameraRepo = MockCameraRepository();
    });

    test('G3-T3: retorna CapturedPhotoEntity en éxito', () async {
      when(() => mockCameraRepo.takePhoto())
          .thenAnswer((_) async => Right(tPhoto));

      final useCase = TakePhotoUseCase(mockCameraRepo);
      final result = await useCase(NoParams());

      expect(result, Right(tPhoto));
    });

    test('G3-T4: retorna CameraFailure si el usuario cancela', () async {
      const failure = CameraFailure(message: 'cancelled');

      when(() => mockCameraRepo.takePhoto())
          .thenAnswer((_) async => const Left(failure));

      final useCase = TakePhotoUseCase(mockCameraRepo);
      final result = await useCase(NoParams());

      expect(result.isLeft(), isTrue);
    });
  });

  // ═══════════════════════════════════════════════════════════
  // SendMessageStreamingUseCase
  // ═══════════════════════════════════════════════════════════
  group('SendMessageStreamingUseCase', () {
    late MockAiChatRepository mockChatRepo;

    setUp(() {
      mockChatRepo = MockAiChatRepository();
    });

    test('G3-T5: emite los tokens del stream correctamente', () async {
      final tokens = ['La chuspa ', 'es una bolsa ', 'ceremonial.'];

      when(() => mockChatRepo.sendMessageStreaming(
            message: any(named: 'message'),
            productContext: any(named: 'productContext'),
          )).thenAnswer(
        (_) => Stream.fromIterable(
          tokens.map((t) => Right<Failure, String>(t)),
        ),
      );

      final useCase = SendMessageStreamingUseCase(mockChatRepo);
      final chunks = await useCase(
        const SendMessageParams(message: '¿Qué es una chuspa?'),
      ).toList();

      expect(chunks.length, 3);
      expect(chunks[0].getOrElse(() => ''), 'La chuspa ');
    });

    test('G3-T6: emite Left cuando hay error de API', () async {
      const failure = AiChatFailure(message: 'API quota exceeded');

      when(() => mockChatRepo.sendMessageStreaming(
            message: any(named: 'message'),
            productContext: any(named: 'productContext'),
          )).thenAnswer(
        (_) => Stream.value(const Left(failure)),
      );

      final useCase = SendMessageStreamingUseCase(mockChatRepo);
      final chunks = await useCase(
        const SendMessageParams(message: 'test'),
      ).toList();

      expect(chunks.first.isLeft(), isTrue);
    });
  });

  // ═══════════════════════════════════════════════════════════
  // AnalyzeImageUseCase
  // ═══════════════════════════════════════════════════════════
  group('AnalyzeImageUseCase', () {
    late MockImageAnalysisRepository mockVisionRepo;

    setUp(() {
      mockVisionRepo = MockImageAnalysisRepository();
    });

    test('G3-T7: emite tokens en modo quick', () async {
      when(() => mockVisionRepo.analyzeImage(
            imageBytes: any(named: 'imageBytes'),
            mode: any(named: 'mode'),
            productContext: any(named: 'productContext'),
          )).thenAnswer(
        (_) => Stream.fromIterable([
          const Right('Textil '),
          const Right('andino.'),
        ]),
      );

      final useCase = AnalyzeImageUseCase(mockVisionRepo);
      final chunks = await useCase(
        AnalyzeImageParams(imageBytes: tImageBytes, mode: AnalysisMode.quick),
      ).toList();

      expect(chunks.length, 2);
    });

    test('G3-T8: emite Left cuando la imagen es inválida', () async {
      when(() => mockVisionRepo.analyzeImage(
            imageBytes: any(named: 'imageBytes'),
            mode: any(named: 'mode'),
            productContext: any(named: 'productContext'),
          )).thenAnswer(
        (_) => Stream.value(
          const Left(VisionAnalysisFailure(message: 'Invalid image format')),
        ),
      );

      final useCase = AnalyzeImageUseCase(mockVisionRepo);
      final chunks = await useCase(
        AnalyzeImageParams(
          imageBytes: tImageBytes,
          mode: AnalysisMode.detailed,
        ),
      ).toList();

      expect(chunks.first.isLeft(), isTrue);
    });
  });
}
