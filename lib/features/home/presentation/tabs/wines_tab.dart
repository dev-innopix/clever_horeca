import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/widgets/network_image_box.dart';
import '../../../catalog/data/mock_catalog_data.dart';
import '../../../catalog/domain/models/wine_model.dart';
import '../screens/producer_detail_screen.dart';
import '../screens/wine_detail_screen.dart';

enum WineSortOrder {
  recommended('Recommended'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low');

  final String label;
  const WineSortOrder(this.label);
}

class WinesTab extends StatefulWidget {
  const WinesTab({super.key});

  @override
  State<WinesTab> createState() => _WinesTabState();
}

class _WinesTabState extends State<WinesTab> {
  bool _showProducers = false;
  WineColor? _selectedColor; // null == All
  final Set<String> _selectedRegions = {};
  final Set<String> _selectedGrapes = {};
  WineSortOrder _sortOrder = WineSortOrder.recommended;

  List<Wine> get _filteredWines {
    final result = MockCatalogData.wines.where((wine) {
      if (_selectedColor != null && wine.color != _selectedColor) {
        return false;
      }
      if (_selectedRegions.isNotEmpty &&
          !_selectedRegions.contains(wine.region)) {
        return false;
      }
      if (_selectedGrapes.isNotEmpty &&
          !wine.grapes.any(_selectedGrapes.contains)) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortOrder) {
      case WineSortOrder.priceLowToHigh:
        result.sort((a, b) => a.priceBottle.compareTo(b.priceBottle));
        break;
      case WineSortOrder.priceHighToLow:
        result.sort((a, b) => b.priceBottle.compareTo(a.priceBottle));
        break;
      case WineSortOrder.recommended:
        break;
    }

    return result;
  }

  int get _activeFilterCount =>
      _selectedRegions.length +
      _selectedGrapes.length +
      (_sortOrder != WineSortOrder.recommended ? 1 : 0);

  void _openFiltersSheet() {
    final allRegions =
        MockCatalogData.wines.map((w) => w.region).toSet().toList()..sort();
    final allGrapes = MockCatalogData.wines
        .expand((w) => w.grapes)
        .toSet()
        .toList()
      ..sort();

    var tempSort = _sortOrder;
    final tempRegions = Set<String>.from(_selectedRegions);
    final tempGrapes = Set<String>.from(_selectedGrapes);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final colorScheme = theme.colorScheme;

            return DraggableScrollableSheet(
              initialChildSize: 0.72,
              minChildSize: 0.5,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Filters',
                            style: theme.textTheme.headlineSmall,
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(LucideIcons.x, size: 20),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: colorScheme.outline),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            'SORT ORDER',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...WineSortOrder.values.map((order) {
                            final isSelected = tempSort == order;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                onTap: () =>
                                    setSheetState(() => tempSort = order),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colorScheme.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? colorScheme.primary
                                          : colorScheme.outline,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        order.label,
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
                                          color: isSelected
                                              ? colorScheme.onPrimary
                                              : colorScheme.primary,
                                        ),
                                      ),
                                      if (isSelected)
                                        Icon(
                                          LucideIcons.check,
                                          size: 16,
                                          color: colorScheme.onPrimary,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          Text(
                            'REGION',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: allRegions.map((region) {
                              final selected = tempRegions.contains(region);
                              return _FilterChipButton(
                                label: region,
                                selected: selected,
                                onTap: () {
                                  setSheetState(() {
                                    if (selected) {
                                      tempRegions.remove(region);
                                    } else {
                                      tempRegions.add(region);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'GRAPES',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: allGrapes.map((grape) {
                              final selected = tempGrapes.contains(grape);
                              return _FilterChipButton(
                                label: grape,
                                selected: selected,
                                onTap: () {
                                  setSheetState(() {
                                    if (selected) {
                                      tempGrapes.remove(grape);
                                    } else {
                                      tempGrapes.add(grape);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        border: Border(
                          top: BorderSide(color: colorScheme.outline),
                        ),
                      ),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                tempSort = WineSortOrder.recommended;
                                tempRegions.clear();
                                tempGrapes.clear();
                              });
                            },
                            child: Text(
                              'Reset',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _sortOrder = tempSort;
                                  _selectedRegions
                                    ..clear()
                                    ..addAll(tempRegions);
                                  _selectedGrapes
                                    ..clear()
                                    ..addAll(tempGrapes);
                                });
                                Navigator.of(sheetContext).pop();
                              },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text('Show Results'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final wines = _filteredWines;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Segmented Toggle + Filter Button
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colorScheme.outline.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: 'Wines',
                        isSelected: !_showProducers,
                        onTap: () => setState(() => _showProducers = false),
                      ),
                    ),
                    Expanded(
                      child: _SegmentButton(
                        label: 'Producers',
                        isSelected: _showProducers,
                        onTap: () => setState(() => _showProducers = true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: _openFiltersSheet,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _activeFilterCount > 0
                      ? colorScheme.primary
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _activeFilterCount > 0
                        ? colorScheme.primary
                        : colorScheme.outline,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.slidersHorizontal,
                      size: 16,
                      color: _activeFilterCount > 0
                          ? colorScheme.onPrimary
                          : colorScheme.primary,
                    ),
                    if (_activeFilterCount > 0) ...[
                      const SizedBox(width: 6),
                      Text(
                        '$_activeFilterCount',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (!_showProducers) ...[
          // Quick Color Filter Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ColorFilterPill(
                  label: 'All',
                  isSelected: _selectedColor == null,
                  onTap: () => setState(() => _selectedColor = null),
                ),
                ...WineColor.values.map((color) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _ColorFilterPill(
                      label: color.label,
                      isSelected: _selectedColor == color,
                      onTap: () => setState(() => _selectedColor = color),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (wines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Text(
                    'No wines match your current filters.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedColor = null;
                        _selectedRegions.clear();
                        _selectedGrapes.clear();
                        _sortOrder = WineSortOrder.recommended;
                      });
                    },
                    child: const Text('Clear all filters'),
                  ),
                ],
              ),
            )
          else
            ...wines.map((wine) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _WineListCard(
                  wine: wine,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WineDetailScreen(wine: wine),
                      ),
                    );
                  },
                ),
              );
            }),
        ] else ...[
          _ProducersGrid(),
        ],
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ColorFilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorFilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? colorScheme.primary : colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _WineListCard extends StatelessWidget {
  final Wine wine;
  final VoidCallback onTap;

  const _WineListCard({
    required this.wine,
    required this.onTap,
  });

  String _formatPrice(double price) {
    return price == price.roundToDouble()
        ? price.toInt().toString()
        : price.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final badgeStyle = _wineBadgeColors(wine.color, isDark);

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Row(
            children: [
              // Color-coded Wine Icon Box
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: badgeStyle.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: badgeStyle.border),
                ),
                child: Icon(
                  LucideIcons.wine,
                  size: 22,
                  color: badgeStyle.icon,
                ),
              ),
              const SizedBox(width: 14),

              // Middle Info Stack
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      wine.producer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _MetaTagChip(text: wine.country.toUpperCase()),
                        _MetaTagChip(text: wine.vintage.toUpperCase()),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Right Pricing Column
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (wine.priceGlass != null) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '€${_formatPrice(wine.priceGlass!)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'GL',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '€${_formatPrice(wine.priceBottle)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'BTL',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '€${_formatPrice(wine.priceBottle)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'BTL',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaTagChip extends StatelessWidget {
  final String text;

  const _MetaTagChip({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10,
          letterSpacing: 0.3,
          fontWeight: FontWeight.w700,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ProducersGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final producerNames =
        MockCatalogData.wines.map((w) => w.producer).toSet().toList()..sort();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: producerNames.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.06,
      ),
      itemBuilder: (context, index) {
        final name = producerNames[index];
        final wines =
            MockCatalogData.wines.where((w) => w.producer == name).toList();
        final sample = wines.first;

        return Material(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProducerDetailScreen(producerName: name),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: NetworkImageBox(
                      imageUrl: sample.producerImage,
                      width: double.infinity,
                      fallbackIcon: LucideIcons.factory,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: Text(
                            '${wines.length} ${wines.length == 1 ? 'Wine' : 'Wines'}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

({Color background, Color border, Color icon}) _wineBadgeColors(
  WineColor color,
  bool isDark,
) {
  if (isDark) {
    switch (color) {
      case WineColor.red:
        return (
          background: const Color(0xFF3B1518),
          border: const Color(0xFF5E2025),
          icon: const Color(0xFFFCA5A5),
        );
      case WineColor.rose:
        return (
          background: const Color(0xFF3B1628),
          border: const Color(0xFF612340),
          icon: const Color(0xFFF9A8D4),
        );
      case WineColor.sparkling:
        return (
          background: const Color(0xFF3A2212),
          border: const Color(0xFF5D351A),
          icon: const Color(0xFFFDBA74),
        );
      case WineColor.white:
        return (
          background: const Color(0xFF362E11),
          border: const Color(0xFF594B1A),
          icon: const Color(0xFFFDE047),
        );
    }
  }

  switch (color) {
    case WineColor.red:
      return (
        background: const Color(0xFFFEF2F2),
        border: const Color(0xFFFEE2E2),
        icon: const Color(0xFFB91C1C),
      );
    case WineColor.rose:
      return (
        background: const Color(0xFFFDF2F8),
        border: const Color(0xFFFCE7F3),
        icon: const Color(0xFFBE185D),
      );
    case WineColor.sparkling:
      return (
        background: const Color(0xFFFFF7ED),
        border: const Color(0xFFFFEDD5),
        icon: const Color(0xFFC2410C),
      );
    case WineColor.white:
      return (
        background: const Color(0xFFFEFCE8),
        border: const Color(0xFFFEF9C3),
        icon: const Color(0xFFA16207),
      );
  }
}
