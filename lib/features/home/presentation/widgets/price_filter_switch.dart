import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/price_filter.dart';

/// The All / Free / For Sale selector above a list of products.
class PriceFilterSwitch extends StatelessWidget {
  final PriceFilter selected;
  final ValueChanged<PriceFilter> onChanged;

  const PriceFilterSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  String _label(BuildContext context, PriceFilter filter) => switch (filter) {
    PriceFilter.all => context.l10n.categoryAll,
    PriceFilter.free => context.l10n.free,
    PriceFilter.forSale => context.l10n.forSale,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.appBorder),
      ),
      // Equal widths, and labels wrap rather than overflow; every segment
      // grows to the height of the tallest one.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final filter in PriceFilter.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: filter == selected,
                  child: Material(
                    color: filter == selected
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      key: ValueKey('price-filter-${filter.name}'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onChanged(filter),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 9,
                        ),
                        child: Center(
                          child: Text(
                            _label(context, filter),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: filter == selected
                                  ? AppColors.onPrimary
                                  : context.appTextPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
