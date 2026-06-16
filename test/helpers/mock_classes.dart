// ============================================================================
//  test/helpers/mock_classes.dart
//  Todos los mocks de Mocktail centralizados en un solo lugar.
// ============================================================================

import 'package:mocktail/mocktail.dart';

import 'package:artesanias_andinas/features/products/domain/repositories/product_repository.dart';
import 'package:artesanias_andinas/features/camera/domain/repositories/camera_repository.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/repositories/image_analysis_repository.dart';

class MockProductRepository extends Mock implements ProductRepository {}

class MockCameraRepository extends Mock implements CameraRepository {}

class MockAiChatRepository extends Mock implements AiChatRepository {}

class MockImageAnalysisRepository extends Mock
    implements ImageAnalysisRepository {}
