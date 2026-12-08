import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';
import 'package:sabor_politecnico/features/branches/domain/usecases/locations_filter.dart';
import 'package:sabor_politecnico/features/branches/presentation/viewmodels/locations_state.dart';

/// Buscador y chips de filtro rápido («Favoritos», «Abiertos ahora» y
/// restaurante) de Locales.
class LocationsFiltersBar extends StatelessWidget {
  const LocationsFiltersBar({
    required this.searchController,
    required this.locState,
    required this.restaurants,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onToggleFavorites,
    required this.onToggleOpenNow,
    required this.onToggleRestaurant,
    super.key,
  });

  final TextEditingController searchController;
  final LocationsState locState;
  final List<RestaurantOption> restaurants;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onToggleFavorites;
  final VoidCallback onToggleOpenNow;
  final ValueChanged<int> onToggleRestaurant;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('locations_search_field'),
          controller: searchController,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.locationsSearchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: locState.searchQuery.isEmpty
                ? null
                : IconButton(
                    key: const Key('locations_search_clear'),
                    onPressed: onClearSearch,
                    tooltip: l10n.locationsSearchClear,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            FilterChip(
              key: const Key('locations_filter_favorites'),
              avatar: Icon(
                locState.onlyFavorites ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: locState.onlyFavorites
                    ? colors.highlight
                    : colors.textSecondary,
              ),
              label: Text(l10n.favoritesChip),
              selected: locState.onlyFavorites,
              onSelected: (_) => onToggleFavorites(),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              selectedColor: colors.accentMuted,
              checkmarkColor: colors.accent,
              showCheckmark: false,
            ),
            FilterChip(
              key: const Key('locations_filter_open'),
              label: Text(l10n.locationsFilterOpenNow),
              selected: locState.onlyOpen,
              onSelected: (_) => onToggleOpenNow(),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              selectedColor: colors.accentMuted,
              checkmarkColor: colors.accent,
            ),
            if (restaurants.length > 1)
              for (final restaurant in restaurants)
                FilterChip(
                  key: Key('locations_filter_restaurant_${restaurant.id}'),
                  label: Text(restaurant.name),
                  selected: locState.restaurantId == restaurant.id,
                  onSelected: (_) => onToggleRestaurant(restaurant.id),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  selectedColor: colors.accentMuted,
                  checkmarkColor: colors.accent,
                ),
          ],
        ),
      ],
    );
  }
}

/// Estado vacío cuando los filtros activos no dejan locales visibles.
class EmptyFilteredLocations extends StatelessWidget {
  const EmptyFilteredLocations({
    required this.onClearFilters,
    this.onlyFavoritesEmpty = false,
    super.key,
  });

  final VoidCallback onClearFilters;
  final bool onlyFavoritesEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Padding(
      key: const Key('locations_filter_empty'),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            onlyFavoritesEmpty ? Icons.favorite_border : Icons.search_off,
            size: 40,
            color: colors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            onlyFavoritesEmpty
                ? l10n.locationsFavoritesEmptyTitle
                : l10n.locationsFilterEmptyTitle,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            onlyFavoritesEmpty
                ? l10n.locationsFavoritesEmptyMessage
                : l10n.locationsFilterEmptyMessage,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('locations_clear_filters'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: onClearFilters,
            child: Text(l10n.locationsClearFilters),
          ),
        ],
      ),
    );
  }
}
