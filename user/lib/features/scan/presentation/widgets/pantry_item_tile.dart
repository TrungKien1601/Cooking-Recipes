import 'package:flutter/material.dart';
import '../../../../core/localization/l10n_helper.dart';
import 'pantry_helpers.dart';

class PantryItemTile extends StatelessWidget {
  final Map<String, dynamic> item;
  final String baseUrl;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const PantryItemTile({
    super.key,
    required this.item,
    required this.baseUrl,
    required this.onDelete,
    required this.onEdit,
  });

  String _fmt(dynamic num) {
    if (num == null) return "0";
    double val = double.tryParse(num.toString()) ?? 0;
    if (val == val.roundToDouble()) return val.toInt().toString();
    return val.toString();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime expDate = PantryHelper.parseDate(item['expiryDate']?.toString());
    final Color cardColor = PantryHelper.getExpirationColor(expDate);
    final Color statusColor = PantryHelper.getTextColor(expDate);

    final String name = item['name'] ?? context.l10n.unnamedItem;
    final double weight = double.tryParse(item['weight']?.toString() ?? '0') ?? 0;
    final double quantity = double.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
    final String unit = item['unit'] ?? "cái";

    final bool isLiquid = [
      'nước', 'sữa', 'dầu', 'mắm', 'bia', 'rượu', 'canh', 'súp', 'lít', 'ml', 'l',
      'water', 'milk', 'oil', 'sauce', 'juice', 'soup', 'broth'
    ].any((k) => name.toLowerCase().contains(k));
    final String subUnit = isLiquid ? "ml" : "g";

    final bool isStandardUnit =
        ['kg', 'g', 'gram', 'ml', 'l', 'lít', 'lit'].contains(unit.toLowerCase());

    final String mainQuantityText = "${_fmt(quantity)} ${DomainLocalizer.unit(context, unit)}";
    String subWeightText = "";

    if (weight > 1 && !isStandardUnit) {
      subWeightText = "≈ ${_fmt(weight)} $subUnit";
    }

    final String storageRaw = item['storage']?.toString().toUpperCase() ?? "FRIDGE";
    final bool isFrozen = storageRaw.contains("ĐÔNG") || storageRaw.contains("FREEZER");

    Color storageColor = Colors.brown;
    IconData storageIcon = Icons.inventory_2;

    if (isFrozen) {
      storageColor = Colors.blue;
      storageIcon = Icons.ac_unit;
    } else if (storageRaw.contains("MÁT") || storageRaw.contains("FRIDGE")) {
      storageColor = Colors.green;
      storageIcon = Icons.kitchen;
    }

    final String? serverImage = item['image_url']?.toString();
    final bool hasServerImage = serverImage != null && serverImage.isNotEmpty;
    final bool isExpired = expDate.difference(DateTime.now()).inDays < 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(
          color: isExpired ? Colors.red : statusColor.withValues(alpha: 0.3),
          width: isExpired ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: hasServerImage
                        ? _buildServerImage(serverImage)
                        : _buildGoogleImage(name),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: storageColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(storageIcon, color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        mainQuantityText,
                        style: TextStyle(
                          color: Colors.grey[800],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (subWeightText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.scale_rounded, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          subWeightText,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isExpired
                          ? Colors.red.withValues(alpha: 0.1)
                          : statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time_filled,
                          size: 14,
                          color: isExpired ? Colors.red : statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          PantryHelper.localizedStatusText(context, expDate),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isExpired ? Colors.red : statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded, color: Colors.blueGrey),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
                const SizedBox(height: 15),
                IconButton(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerImage(String path) {
    return Image.network(
      PantryHelper.getValidImageUrl(path, baseUrl),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(Icons.fastfood, color: Colors.grey),
    );
  }

  Widget _buildGoogleImage(String query) {
    return FutureBuilder<String>(
      future: ImageSearchHelper.findImage(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          return Image.network(
            snapshot.data!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.fastfood, color: Colors.grey),
          );
        }
        return const Icon(Icons.fastfood, color: Colors.grey);
      },
    );
  }
}
