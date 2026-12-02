import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/images/cached_remote_image_provider.dart';
import 'package:sabor_politecnico/core/images/remote_image_provider.dart';
import 'package:sabor_politecnico/shared/widgets/product_image.dart';
import 'package:sabor_politecnico/shared/widgets/remote_image_provider_scope.dart';

import '../../helpers/fake_remote_image_provider.dart';

void main() {
  const sampleUrl =
      'https://demo.supabase.co/storage/v1/object/public/productos/p1.webp';

  late ui.Image testImage;

  setUpAll(() async {
    testImage = await createTestImage(width: 2, height: 2);
  });

  tearDownAll(() {
    testImage.dispose();
  });

  FakeRemoteImageProvider makeProvider({
    Set<String> failingUrls = const {},
    bool failAll = false,
    Completer<void>? gate,
  }) => FakeRemoteImageProvider(
    image: testImage,
    failingUrls: failingUrls,
    failAll: failAll,
    gate: gate,
  );

  Widget wrap(
    Widget child, {
    RemoteImageProvider? scopedProvider,
    bool disableAnimations = false,
  }) {
    final app = MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Scaffold(body: Center(child: child)),
      ),
    );
    if (scopedProvider == null) return app;
    return RemoteImageProviderScope(provider: scopedProvider, child: app);
  }

  group('ProductImage', () {
    testWidgets('muestra la foto de red cuando hay imageUrl y responde bien', (
      tester,
    ) async {
      final provider = makeProvider();

      await tester.pumpWidget(
        wrap(
          ProductImage(
            imagenCodigo: 'bandeja_paisa',
            imageUrl: sampleUrl,
            semanticLabel: 'Bandeja paisa',
            remoteImageProvider: provider,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(provider.requestedUrls, [sampleUrl]);
      expect(
        find.byKey(const ValueKey('product_image_net_$sampleUrl')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const ValueKey(
            'product_image_asset_assets/images/productos/bandeja_paisa.webp',
          ),
        ),
        findsNothing,
      );
      expect(find.byIcon(Icons.restaurant_menu), findsNothing);
    });

    testWidgets(
      'si falla la red, usa el asset local según imagen_codigo como respaldo',
      (tester) async {
        final provider = makeProvider(failAll: true);

        await tester.pumpWidget(
          wrap(
            ProductImage(
              imagenCodigo: 'bandeja_paisa',
              imageUrl: sampleUrl,
              semanticLabel: 'Bandeja paisa',
              remoteImageProvider: provider,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(provider.requestedUrls, [sampleUrl]);
        expect(
          find.byKey(
            const ValueKey(
              'product_image_asset_assets/images/productos/bandeja_paisa.webp',
            ),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.restaurant_menu), findsNothing);
      },
    );

    testWidgets(
      'si falla la red y el asset no existe (o falta), muestra el marcador',
      (tester) async {
        final provider = makeProvider(failAll: true);

        await tester.pumpWidget(
          wrap(
            ProductImage(
              imagenCodigo: 'no_existe_en_assets',
              imageUrl: sampleUrl,
              semanticLabel: 'Plato nuevo',
              remoteImageProvider: provider,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(provider.requestedUrls, [sampleUrl]);
        expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
        expect(
          find.byKey(const ValueKey('product_image_placeholder')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'sin imageUrl o con URL inválida va directo al asset local sin pedir red',
      (tester) async {
        final provider = makeProvider();

        await tester.pumpWidget(
          wrap(
            ProductImage(
              imagenCodigo: 'bandeja_paisa',
              imageUrl: '   ',
              semanticLabel: 'Bandeja paisa',
              remoteImageProvider: provider,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(provider.requestedUrls, isEmpty);
        expect(
          find.byKey(
            const ValueKey(
              'product_image_asset_assets/images/productos/bandeja_paisa.webp',
            ),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.restaurant_menu), findsNothing);
      },
    );

    testWidgets('sin imageUrl ni imagen_codigo muestra el marcador', (
      tester,
    ) async {
      final provider = makeProvider();

      await tester.pumpWidget(
        wrap(
          ProductImage(
            imagenCodigo: null,
            imageUrl: null,
            remoteImageProvider: provider,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(provider.requestedUrls, isEmpty);
      expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
    });

    testWidgets(
      'muestra placeholder mientras descarga y hace fundido al llegar',
      (tester) async {
        final gate = Completer<void>();
        final provider = makeProvider(gate: gate);

        await tester.pumpWidget(
          wrap(
            ProductImage(
              imagenCodigo: null,
              imageUrl: '$sampleUrl?v=pending',
              semanticLabel: 'Seco de pollo',
              remoteImageProvider: provider,
            ),
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('product_image_loading')),
          findsOneWidget,
        );
        expect(find.byType(AnimatedSwitcher), findsOneWidget);

        gate.complete();
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('product_image_loading')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('product_image_loaded')),
          findsOneWidget,
        );
      },
    );

    testWidgets('respeta reducir movimiento sin AnimatedSwitcher', (
      tester,
    ) async {
      final gate = Completer<void>();
      final provider = await FakeRemoteImageProvider.create(gate: gate);

      await tester.pumpWidget(
        wrap(
          ProductImage(
            imagenCodigo: null,
            imageUrl: '$sampleUrl?v=reduced',
            remoteImageProvider: provider,
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();

      expect(find.byType(AnimatedSwitcher), findsNothing);
      expect(
        find.byKey(const ValueKey('product_image_loading')),
        findsOneWidget,
      );

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('product_image_loading')), findsNothing);
    });

    testWidgets(
      'no parpadea al recargar el catálogo con la misma URL (caché y gapless)',
      (tester) async {
        final provider = makeProvider();
        const reloadUrl = '$sampleUrl?v=stable';

        await tester.pumpWidget(
          wrap(
            ProductImage(
              imagenCodigo: 'bandeja_paisa',
              imageUrl: reloadUrl,
              semanticLabel: 'Bandeja paisa',
              remoteImageProvider: provider,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final firstImage = tester.widget<Image>(
          find.byKey(const ValueKey('product_image_net_$reloadUrl')),
        );
        expect(firstImage.gaplessPlayback, isTrue);

        // Reconstrucción simulando recarga del catálogo con la misma URL.
        await tester.pumpWidget(
          wrap(
            ProductImage(
              imagenCodigo: 'bandeja_paisa',
              imageUrl: reloadUrl,
              semanticLabel: 'Bandeja paisa',
              remoteImageProvider: provider,
            ),
          ),
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('product_image_loading')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('product_image_net_$reloadUrl')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'toma RemoteImageProvider desde RemoteImageProviderScope si no se pasa directo',
      (tester) async {
        final provider = makeProvider();

        await tester.pumpWidget(
          wrap(
            const ProductImage(
              imagenCodigo: 'bandeja_paisa',
              imageUrl: '$sampleUrl?v=scoped',
              semanticLabel: 'Bandeja paisa',
            ),
            scopedProvider: provider,
          ),
        );
        await tester.pumpAndSettle();

        expect(provider.requestedUrls, ['$sampleUrl?v=scoped']);
        expect(
          find.byKey(const ValueKey('product_image_net_$sampleUrl?v=scoped')),
          findsOneWidget,
        );
      },
    );

    testWidgets('expone semanticLabel con el nombre del producto como imagen', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final provider = makeProvider();

      await tester.pumpWidget(
        wrap(
          ProductImage(
            imagenCodigo: 'bandeja_paisa',
            imageUrl: '$sampleUrl?v=a11y',
            semanticLabel: 'Bandeja paisa',
            remoteImageProvider: provider,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final semantics = tester.getSemantics(find.byType(ProductImage));
      expect(semantics.label, 'Bandeja paisa');
      expect(semantics.flagsCollection.isImage, isTrue);

      handle.dispose();
    });

    test(
      'CachedRemoteImageProvider produce claves iguales para la misma URL',
      () {
        const provider = CachedRemoteImageProvider();
        final a = provider.resolve(
          sampleUrl,
          cacheWidth: 240,
          cacheHeight: 240,
        );
        final b = provider.resolve(
          sampleUrl,
          cacheWidth: 240,
          cacheHeight: 240,
        );
        final c = provider.resolve(
          '$sampleUrl?v=2',
          cacheWidth: 240,
          cacheHeight: 240,
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
        expect(a, isNot(equals(c)));
      },
    );
  });
}
