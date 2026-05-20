import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PriceBreakdownCard extends StatelessWidget {
  final Map<String, dynamic> breakdown;
  final int total;

  const PriceBreakdownCard({
    super.key,
    required this.breakdown,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = <String, int>{};

    // Parse breakdown map values as int
    breakdown.forEach((key, value) {
      if (key.toLowerCase() == 'total')
        return; // Skip showing total as a breakdown item
      final intVal = (value as num?)?.toInt() ?? 0;
      if (intVal > 0) {
        items[_labelFor(key)] = intVal;
      }
    });

    // Fallback if breakdown is empty
    if (items.isEmpty) {
      items['Service Charge'] = total;
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: colors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Price Breakdown',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, indent: 20, endIndent: 20, color: colors.border),

          // Items
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              children: items.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        e.key,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        'PKR ${e.value}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          // Highlighted Total Block
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.mutedFill.withOpacity(
                  Theme.of(context).brightness == Brightness.dark ? 0.4 : 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Amount',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Inclusive of all charges',
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Text(
                  'PKR $total',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? colors.mutedTextOnGreen
                        : colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _labelFor(String key) {
    switch (key.toLowerCase()) {
      case 'base':
      case 'basecharge':
        return 'Base Charge';
      case 'visit':
      case 'visitfee':
        return 'Visit Fee';
      case 'distance':
      case 'distancefee':
        return 'Distance Fee';
      case 'urgency':
      case 'urgencyfee':
        return 'Urgency Fee';
      case 'tax':
        return 'Tax';
      default:
        return key[0].toUpperCase() + key.substring(1);
    }
  }
}
