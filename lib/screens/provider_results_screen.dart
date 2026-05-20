import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/booking_provider.dart';
import '../widgets/provider_card.dart';
import 'confirm_booking_screen.dart';

class ProviderResultsScreen extends StatefulWidget {
  const ProviderResultsScreen({super.key});

  @override
  State<ProviderResultsScreen> createState() => _ProviderResultsScreenState();
}

class _ProviderResultsScreenState extends State<ProviderResultsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    final bp = context.read<BookingProvider>();
    if (!bp.isResultsAutoBookCancelled) {
      _progressController.reverse(from: 1.0);
      _progressController.addStatusListener((status) {
        if (status == AnimationStatus.dismissed) {
          _autoProceed();
        }
      });
    }
  }

  void _autoProceed() {
    final bp = context.read<BookingProvider>();
    if (bp.isResultsAutoBookCancelled) return;
    final recommended = bp.selectedProvider;
    if (recommended != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConfirmBookingScreen(providerModel: recommended),
        ),
      );
    }
  }

  void _cancelTimer() {
    _progressController.stop();
    final bp = context.read<BookingProvider>();
    bp.cancelResultsAutoBook();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Widget _buildAutoBookingBanner(
      BookingProvider provider, ColorScheme colors, bool isDark) {
    if (provider.isResultsAutoBookCancelled) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary.withOpacity(0.08),
            colors.primary.withOpacity(0.18),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withOpacity(0.4), width: 1.5),
      ),
      child: AnimatedBuilder(
        animation: _progressController,
        builder: (context, child) {
          final secondsLeft = (10 * _progressController.value).ceil();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colors.primary.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.smart_toy_outlined,
                      color: colors.primary,
                      size: 20,
                    )
                        .animate(
                          onPlay: (controller) =>
                              controller.repeat(reverse: true),
                        )
                        .scaleXY(begin: 0.9, end: 1.1, duration: 800.ms),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Auto-Booking Active',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Navigating to confirm booking in $secondsLeft seconds...',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _cancelTimer,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.error,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    child: const Text('Cancel',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progressController.value,
                  backgroundColor: colors.primary.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  minHeight: 4,
                ),
              ),
            ],
          );
        },
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final parsed = provider.parsedRequest;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          '${parsed?.serviceType ?? 'Service'} — ${parsed?.location ?? 'Location'}',
          style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        iconTheme: IconThemeData(color: colors.onSurface),
      ),
      body: provider.providers.isEmpty
          ? Center(
              child: Text(
                'No providers found.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildAutoBookingBanner(provider, colors, isDark),
                Text(
                  'AI matched these top providers. Click "Why Choose?" to see matching details.',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ...provider.providers.map((p) {
                  final isRecommended = p.id == provider.selectedProvider?.id;
                  return ProviderCard(
                    provider: p,
                    isRecommended: isRecommended,
                    onBook: () {
                      _cancelTimer();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ConfirmBookingScreen(providerModel: p),
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
    );
  }
}
