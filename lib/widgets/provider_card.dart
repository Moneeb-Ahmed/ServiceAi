import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/provider_model.dart';

class ProviderCard extends StatefulWidget {
  final ProviderModel provider;
  final bool isRecommended;
  final VoidCallback onBook;

  const ProviderCard({
    super.key,
    required this.provider,
    required this.isRecommended,
    required this.onBook,
  });

  @override
  State<ProviderCard> createState() => _ProviderCardState();
}

class _ProviderCardState extends State<ProviderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isRecommended ? colors.primary : colors.border,
          width: widget.isRecommended ? (isDark ? 1.5 : 2) : 0.5,
        ),
        boxShadow: widget.isRecommended && !isDark
            ? [
                BoxShadow(
                  color: colors.primary.withOpacity(0.15),
                  blurRadius: 12,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row ──────────────────────────────────────────────────
            Row(
              children: [
                // Avatar
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: colors.mutedFill,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        color: colors.mutedTextOnGreen,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          if (widget.isRecommended)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                'AI Pick',
                                style: TextStyle(
                                  color: colors.onPrimary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p.specialization,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Rating + chips ───────────────────────────────────────────────
            Row(
              children: [
                _buildStars(p.rating, colors.warning),
                const SizedBox(width: 4),
                Text(
                  p.rating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                _chip(
                  Icons.location_on,
                  p.distance == 'N/A' || p.distance.isEmpty
                      ? 'N/A'
                      : (p.distance.toLowerCase().contains('km')
                          ? p.distance
                          : '${p.distance} km'),
                  colors,
                ),
                const SizedBox(width: 4),
                _chip(
                  Icons.directions_car,
                  p.travelTime == 'N/A' || p.travelTime.isEmpty
                      ? 'N/A'
                      : (p.travelTime.toLowerCase().contains('min')
                          ? p.travelTime
                          : '${p.travelTime} mins'),
                  colors,
                ),
                const Spacer(),
                _scoreBadge(p.score, colors),
              ],
            ),

            const SizedBox(height: 10),

            // ── Price + slots ────────────────────────────────────────────────
            Row(
              children: [
                Text(
                  'PKR ${p.estimatedPrice}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
                Text(
                  ' est.',
                  style:
                      TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                ),
                const Spacer(),
                if (p.availableSlots.isNotEmpty)
                  Flexible(
                    child: Text(
                      p.availableSlots.take(3).join(' ✓  ') + ' ✓',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),

            // ── Expandable why-selected ──────────────────────────────────────
            if (widget.isRecommended && p.whySelected.isNotEmpty) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(
                  children: [
                    Text(
                      _expanded ? 'Hide' : 'Why Choose?',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 16,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                child: _expanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.mutedFill,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.whySelected,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? colors.onSurface
                                  : AppColors.lightTextPrimary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],

            const SizedBox(height: 12),

            // ── Book button ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onBook,
                child: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStars(double rating, Color starColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          i < rating.floor()
              ? Icons.star
              : (i < rating ? Icons.star_half : Icons.star_border),
          size: 14,
          color: starColor,
        );
      }),
    );
  }

  Widget _chip(IconData icon, String label, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.mutedFill,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: colors.onSurfaceVariant),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _scoreBadge(int score, ColorScheme colors) {
    Color color;
    if (score >= 80) {
      color = Colors.green.shade600;
    } else if (score >= 60) {
      color = colors.warning;
    } else {
      color = colors.error;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 0.5),
      ),
      child: Text(
        '$score/100',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
