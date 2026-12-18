import 'package:material_ui/material_ui.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/core/utils/unit_formatter.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';

import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';

class CheckoutItemsList extends StatelessWidget {
  final List<CartItem> items;

  const CheckoutItemsList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final colorTheme = Theme.of(context).colorScheme;
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tus productos',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];

              final String displayQuantity = item.measurementUnit.format(
                item.quantity,
              );

              final bool isWeightOrVolume =
                  item.measurementUnit == MeasurementUnit.gram ||
                  item.measurementUnit == MeasurementUnit.milliliter;

              final double multiplier = isWeightOrVolume
                  ? (item.quantity / 1000)
                  : item.quantity.toDouble();

              final int itemTotal = (multiplier * item.unitPrice).round();

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 55,
                    height: 55,
                    child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                        ? Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _ImagePlaceholder(colorTheme: colorTheme),
                          )
                        : _ImagePlaceholder(colorTheme: colorTheme),
                  ),
                ),

                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Cantidad: $displayQuantity',
                  style: TextStyle(color: colorTheme.onSurfaceVariant),
                ),
                trailing: Text(
                  itemTotal.toCurrencyFormat,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colorTheme.secondaryContainer,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final ColorScheme colorTheme;
  const _ImagePlaceholder({required this.colorTheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colorTheme.surfaceContainerHighest,
      child: Icon(
        Icons.image_not_supported,
        color: colorTheme.onSurfaceVariant,
      ),
    );
  }
}
