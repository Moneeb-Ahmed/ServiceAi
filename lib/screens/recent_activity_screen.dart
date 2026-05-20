import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../models/provider_model.dart';
import '../main.dart';
import 'confirm_booking_screen.dart';

class RecentActivityScreen extends StatefulWidget {
  const RecentActivityScreen({super.key});

  @override
  State<RecentActivityScreen> createState() => _RecentActivityScreenState();
}

class _RecentActivityScreenState extends State<RecentActivityScreen> {
  IconData _getServiceIcon(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'ac repair':
      case 'ac installation':
        return Icons.ac_unit_outlined;
      case 'plumber':
      case 'plumbing':
        return Icons.plumbing_outlined;
      case 'electrician':
      case 'electrical':
        return Icons.bolt_outlined;
      case 'painter':
      case 'painting':
        return Icons.brush_outlined;
      case 'pest control':
        return Icons.bug_report_outlined;
      case 'gardener':
      case 'gardening':
        return Icons.local_florist_outlined;
      case 'carpenter':
      case 'carpentry':
        return Icons.construction_outlined;
      case 'cleaner':
      case 'cleaning':
        return Icons.cleaning_services_outlined;
      case 'tutor':
      case 'education':
        return Icons.school_outlined;
      case 'mechanic':
        return Icons.build_outlined;
      case 'beautician':
        return Icons.spa_outlined;
      case 'driver':
        return Icons.drive_eta_outlined;
      default:
        return Icons.home_repair_service_outlined;
    }
  }

  Future<void> _handleRebook(BookingModel booking) async {
    final bp = context.read<BookingProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (ctx) => _RebookAvailabilityDialog(
        providerName: booking.providerName,
        serviceType: booking.serviceType,
      ),
    );

    ProviderModel providerModel;
    try {
      final data = await supabase
          .from('providers')
          .select()
          .eq('id', booking.providerId)
          .maybeSingle();

      if (data != null) {
        providerModel = ProviderModel(
          id: data['id']?.toString() ?? booking.providerId,
          name: data['name']?.toString() ?? booking.providerName,
          phone: data['phone_number']?.toString() ?? '',
          rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
          distance: '2.5 km',
          travelTime: '15 mins',
          hourlyRate: (data['hourly_rate'] as num?)?.toInt() ?? booking.price,
          estimatedPrice: booking.price,
          availableSlots: (data['available_slots']?.toString() ?? '').split(',').where((s) => s.isNotEmpty).toList(),
          specialization: data['specialization']?.toString() ?? booking.serviceType,
          score: 100,
          rank: 1,
          whySelected: 'Previously booked provider',
          priceBreakdown: booking.priceBreakdown.isNotEmpty
              ? booking.priceBreakdown
              : {'Service Fee': booking.price},
        );
      } else {
        throw Exception('Provider not found');
      }
    } catch (e) {
      providerModel = ProviderModel(
        id: booking.providerId,
        name: booking.providerName,
        phone: '',
        rating: 4.8,
        distance: '2.5 km',
        travelTime: '15 mins',
        hourlyRate: booking.price,
        estimatedPrice: booking.price,
        availableSlots: [],
        specialization: booking.serviceType,
        score: 100,
        rank: 1,
        whySelected: 'Previously booked provider',
        priceBreakdown: booking.priceBreakdown.isNotEmpty
            ? booking.priceBreakdown
            : {'Service Fee': booking.price},
      );
    }

    if (mounted) Navigator.of(context, rootNavigator: true).pop();

    if (!mounted) return;

    bp.resetAutoBookingFlags();
    bp.selectedProvider = providerModel;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConfirmBookingScreen(
          providerModel: providerModel,
          isRebook: true,
        ),
      ),
    );
  }

  Widget _buildRecentActivityCard(
    BuildContext context,
    BookingModel booking,
    ColorScheme colors,
    BookingProvider provider,
  ) {
    final service = booking.serviceType;
    final providerName = booking.providerName;

    final review = provider.myReviews.firstWhere(
      (r) =>
          r.providerName.toLowerCase().trim() ==
          booking.providerName.toLowerCase().trim(),
      orElse: () => ReviewModel(
          providerName: '', serviceType: '', rating: 0, comment: '', date: ''),
    );
    final hasReview = review.providerName.isNotEmpty;
    final hasProviderRating = booking.providerRating != null && booking.providerRating! > 0;
    
    String ratingLabel = 'Not Rated';
    if (hasReview) {
      ratingLabel = '${review.rating}.0';
    } else if (hasProviderRating) {
      ratingLabel = booking.providerRating!.toStringAsFixed(1);
    }
    final icon = _getServiceIcon(service);

    final primaryColor = colors.primary;
    final secondaryColor = colors.secondary;
    final mutedFill = colors.mutedFill;
    final borderColor = colors.border;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String statusText = booking.status;
    Color badgeColor = colors.mutedTextOnGreen;
    Color badgeBg = colors.mutedFill;

    if (booking.status == 'Completed') {
      statusText = 'Completed';
      badgeColor = isDark ? colors.secondary : const Color(0xFF1B4332);
      badgeBg =
          isDark ? colors.mutedFill.withOpacity(0.3) : Colors.green.shade50;
    } else if (booking.status == 'Cancelled') {
      statusText = 'Cancelled';
      badgeColor = colors.error;
      badgeBg = colors.error.withOpacity(0.1);
    } else {
      statusText = 'Active';
      badgeColor = colors.primary;
      badgeBg = colors.primary.withOpacity(0.1);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.01),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: mutedFill,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: primaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$service · $providerName',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    statusText,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${booking.date} · ${booking.time}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    (hasReview || hasProviderRating) ? Icons.star : Icons.star_outline,
                    size: 14,
                    color: (hasReview || hasProviderRating) ? secondaryColor : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    ratingLabel,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color:
                          (hasReview || hasProviderRating) ? secondaryColor : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _handleRebook(booking),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor.withOpacity(0.12),
                  foregroundColor: primaryColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Rebook ›',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final colors = Theme.of(context).colorScheme;
    final bookings = provider.allBookings;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Recent Activity',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: colors.onSurface, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
      ),
      body: bookings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 64,
                    color: colors.onSurfaceVariant.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No bookings found',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildRecentActivityCard(context, booking, colors, provider),
                );
              },
            ).animate().fadeIn(duration: 400.ms),
    );
  }
}

class _RebookAvailabilityDialog extends StatefulWidget {
  final String providerName;
  final String serviceType;

  const _RebookAvailabilityDialog({
    required this.providerName,
    required this.serviceType,
  });

  @override
  State<_RebookAvailabilityDialog> createState() =>
      _RebookAvailabilityDialogState();
}

class _RebookAvailabilityDialogState extends State<_RebookAvailabilityDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _dotController;
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _dotCount = _dotCount == 3 ? 1 : _dotCount + 1;
          });
          _dotController.forward(from: 0);
        }
      });
    _dotController.forward();
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dots = '.' * _dotCount;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 28),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_protected_setup_rounded,
                  color: colors.primary,
                  size: 32,
                ),
              )
                  .animate(
                    onPlay: (c) => c.repeat(reverse: true),
                  )
                  .scaleXY(
                      begin: 0.88,
                      end: 1.0,
                      duration: 700.ms,
                      curve: Curves.easeInOut),
              const SizedBox(height: 20),
              Text(
                'Checking Availability$dots',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.providerName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                widget.serviceType,
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: colors.primary.withOpacity(0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
