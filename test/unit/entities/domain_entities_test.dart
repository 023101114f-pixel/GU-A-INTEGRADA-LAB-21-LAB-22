// ============================================================================
// test/unit/entities/domain_entities_test.dart
//
// Grupo 1 + Grupo 2
// 10 tests de entidades del dominio
// ============================================================================

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  // ═══════════════════════════════════════════════════════════
  // PRODUCT ENTITY
  // ═══════════════════════════════════════════════════════════

  group('ProductEntity', () {
    test('G1-T1: producto con stock mayor a cero está disponible', () {
      expect(tProduct1.isAvailable, isTrue);
    });

    test('G1-T2: producto premium cuando precio supera 200', () {
      final premium = tProduct1.copyWith(
        price: 250.0,
      );

      expect(premium.isPremium, isTrue);
    });

    test('G1-T3: formattedPrice devuelve formato correcto', () {
      expect(
        tProduct1.formattedPrice,
        'S/. 45.00',
      );
    });

    test('G1-T4: stockStatus muestra Disponible', () {
      expect(
        tProduct1.stockStatus,
        contains('Disponible'),
      );
    });
  });

  // ═══════════════════════════════════════════════════════════
  // CAPTURED PHOTO ENTITY
  // ═══════════════════════════════════════════════════════════

  group('CapturedPhotoEntity', () {
    test('G1-T5: foto dentro del límite permitido', () {
      expect(
        tPhoto.isWithinSizeLimit,
        isTrue,
      );
    });

    test('G1-T6: foto puede utilizarse para producto', () {
      expect(
        tPhoto.canBeUsedForProduct,
        isTrue,
      );
    });
  });

  // ═══════════════════════════════════════════════════════════
  // CHAT MESSAGE ENTITY
  // ═══════════════════════════════════════════════════════════

  group('ChatMessageEntity', () {
    test('G2-T1: mensaje del usuario NO proviene del modelo', () {
      expect(
        tUserMessage.isFromModel,
        isFalse,
      );
    });

    test('G2-T2: mensaje del modelo proviene del modelo', () {
      expect(
        tModelMessage.isFromModel,
        isTrue,
      );
    });
  });

  // ═══════════════════════════════════════════════════════════
  // CRAFT ANALYSIS ENTITY
  // ═══════════════════════════════════════════════════════════

  group('CraftAnalysisEntity', () {
    test('G2-T3: análisis completo cuando tiene texto', () {
      expect(
        tAnalysis.isComplete,
        isTrue,
      );
    });

    test('G2-T4: análisis quick retorna true', () {
      expect(
        tAnalysis.isQuick,
        isTrue,
      );
    });
  });
}
