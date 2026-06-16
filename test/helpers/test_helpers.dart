// ============================================================================
// test/helpers/test_helpers.dart
// Objetos reutilizables para todos los tests
// ============================================================================

import 'dart:typed_data';

import 'package:artesanias_andinas/features/products/domain/entities/product_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';

// ─────────────────────────────────────────────────────────────
// PRODUCTOS DE PRUEBA
// ─────────────────────────────────────────────────────────────

const tProduct1 = ProductEntity(
  id: 1,
  name: 'Chuspa Inca',
  description: 'Bolsa ceremonial tejida',
  price: 45.0,
  category: ProductCategory.textiles,
  imageUrl: 'https://example.com/chuspa.jpg',
  stock: 10,
  artisan: 'María Quispe',
  origin: 'Cusco',
);

const tProduct2 = ProductEntity(
  id: 2,
  name: 'Mate Burilado',
  description: 'Arte en calabaza',
  price: 30.0,
  category: ProductCategory.ceramica,
  imageUrl: '',
  stock: 5,
  artisan: 'Juan Ccori',
  origin: 'Huancayo',
);

// Lista const: ambos elementos son const, así que la lista también puede serlo
const tProducts = [
  tProduct1,
  tProduct2,
];

// ─────────────────────────────────────────────────────────────
// FOTO CAPTURADA DE PRUEBA
// ─────────────────────────────────────────────────────────────
// No puede ser const: DateTime(...) no tiene constructor const en Dart.

final tPhoto = CapturedPhotoEntity(
  localPath: '/tmp/artesania_test.jpg',
  fileSizeBytes: 512 * 1024, // 512 KB
  capturedAt: DateTime(2026, 6, 1),
  source: PhotoSource.camera,
);

final tLargePhoto = tPhoto.copyWith(
  localPath: '/tmp/artesania_grande.jpg',
);

// ─────────────────────────────────────────────────────────────
// MENSAJES DE CHAT
// ─────────────────────────────────────────────────────────────

final tUserMessage = ChatMessageEntity(
  id: 'msg-001',
  text: '¿Qué es una chuspa?',
  role: MessageRole.user,
  timestamp: DateTime(2026, 6, 1),
);

final tModelMessage = ChatMessageEntity(
  id: 'msg-002',
  text: 'La chuspa es una bolsa ceremonial andina...',
  role: MessageRole.model,
  timestamp: DateTime(2026, 6, 1),
);

// ─────────────────────────────────────────────────────────────
// ANÁLISIS VISUAL
// ─────────────────────────────────────────────────────────────

final tAnalysis = CraftAnalysisEntity(
  id: 'ana-001',
  imagePath: '/tmp/artesania.jpg',
  analysisText: 'Textil andino con técnica inca. Lana de alpaca.',
  mode: AnalysisMode.quick,
  analyzedAt: DateTime(2026, 6, 1),
);

// ─────────────────────────────────────────────────────────────
// BYTES DE IMAGEN PARA TESTS
// ─────────────────────────────────────────────────────────────

final tImageBytes = Uint8List(100);
