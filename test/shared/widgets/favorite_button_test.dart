import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/shell/favorite_actions.dart';
import 'package:sabor_politecnico/app/theme/app_theme.dart';
import 'package:sabor_politecnico/core/config/key_value_store.dart';
import 'package:sabor_politecnico/core/favorites/favorites_repository_impl.dart';
import 'package:sabor_politecnico/core/favorites/favorites_viewmodel.dart';
import 'package:sabor_politecnico/shared/widgets/favorite_button.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: appLocales,
  builder: (context, inner) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: inner!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('FavoriteButton', () {
    testWidgets(
      'expone semántica Agregar/Quitar, estado selected y objetivo de 48 dp',
      (tester) async {
        final semantics = tester.ensureSemantics();
        var taps = 0;

        await tester.pumpWidget(
          _wrap(FavoriteButton(isFavorite: false, onPressed: () => taps++)),
        );

        final button = find.byType(FavoriteButton);
        final size = tester.getSize(button);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
        expect(find.byIcon(Icons.favorite_border), findsOneWidget);
        expect(
          tester.getSemantics(button),
          matchesSemantics(
            label: 'Agregar a favoritos',
            isButton: true,
            hasSelectedState: true,
            isSelected: false,
            hasTapAction: true,
          ),
        );

        await tester.tap(button);
        expect(taps, 1);

        await tester.pumpWidget(
          _wrap(
            FavoriteButton(
              isFavorite: true,
              elevated: true,
              onPressed: () => taps++,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(
          tester.getSemantics(button),
          matchesSemantics(
            label: 'Quitar de favoritos',
            isButton: true,
            hasSelectedState: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );

        semantics.dispose();
      },
    );

    testWidgets('respeta MediaQuery.disableAnimationsOf', (tester) async {
      await tester.pumpWidget(
        _wrap(
          FavoriteButton(isFavorite: false, onPressed: () {}),
          disableAnimations: true,
        ),
      );
      expect(find.byType(AnimatedSwitcher), findsNothing);

      await tester.pumpWidget(
        _wrap(
          FavoriteButton(isFavorite: false, onPressed: () {}),
          disableAnimations: false,
        ),
      );
      expect(find.byType(AnimatedSwitcher), findsOneWidget);
    });
  });

  group('ProductFavoriteButton y BranchFavoriteButton', () {
    testWidgets(
      'muestran SnackBar Guardado/Quitado de favoritos y Deshacer revierte',
      (tester) async {
        final vm = FavoritesViewModel(
          FavoritesRepositoryImpl(MemoryKeyValueStore()),
        );
        addTearDown(vm.close);
        await vm.load();

        await tester.pumpWidget(
          BlocProvider.value(
            value: vm,
            child: _wrap(
              const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ProductFavoriteButton(
                    key: Key('product_favorite_7'),
                    productId: 7,
                  ),
                  BranchFavoriteButton(
                    key: Key('location_favorite_10'),
                    branchId: 10,
                  ),
                ],
              ),
              disableAnimations: true,
            ),
          ),
        );

        // Guardar producto y deshacer.
        await tester.tap(find.byKey(const Key('product_favorite_7')));
        await tester.pumpAndSettle();
        expect(vm.state.isProductFavorite(7), isTrue);
        expect(find.text('Guardado en favoritos'), findsOneWidget);
        expect(find.text('Deshacer'), findsOneWidget);

        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();
        expect(vm.state.isProductFavorite(7), isFalse);

        // Guardar y luego quitar sucursal y deshacer la eliminación.
        await tester.tap(find.byKey(const Key('location_favorite_10')));
        await tester.pumpAndSettle();
        expect(vm.state.isBranchFavorite(10), isTrue);

        await tester.tap(find.byKey(const Key('location_favorite_10')));
        await tester.pumpAndSettle();
        expect(vm.state.isBranchFavorite(10), isFalse);
        expect(find.text('Quitado de favoritos'), findsOneWidget);

        await tester.tap(find.text('Deshacer'));
        await tester.pumpAndSettle();
        expect(vm.state.isBranchFavorite(10), isTrue);
      },
    );
  });
}
