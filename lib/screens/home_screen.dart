import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/three_dots_loader.dart';
import 'provider_results_screen.dart';
import 'no_provider_screen.dart';
import 'confirm_booking_screen.dart';
import 'recent_activity_screen.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../models/provider_model.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  int _currentServicePage = 0;
  late PageController _pageController;

  // Voice cursor tracking: where voice text begins and how many chars were inserted
  int _voiceInsertOffset = 0;
  int _voiceInsertedLength = 0;

  static const _allServices = [
    {'name': 'AC Repair', 'icon': Icons.ac_unit_outlined},
    {'name': 'Plumber', 'icon': Icons.plumbing_outlined},
    {'name': 'Electrician', 'icon': Icons.bolt_outlined},
    {'name': 'Painter', 'icon': Icons.brush_outlined},
    {'name': 'Pest Control', 'icon': Icons.bug_report_outlined},
    {'name': 'Gardener', 'icon': Icons.local_florist_outlined},
    {'name': 'Carpenter', 'icon': Icons.construction_outlined},
    {'name': 'Cleaner', 'icon': Icons.cleaning_services_outlined},
    {'name': 'Tutor', 'icon': Icons.school_outlined},
    {'name': 'Mechanic', 'icon': Icons.build_outlined},
    {'name': 'Beautician', 'icon': Icons.spa_outlined},
    {'name': 'Driver', 'icon': Icons.drive_eta_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleSearch() async {
    FocusScope.of(context).unfocus();
    final text = _searchCtrl.text.trim();
    if (text.isEmpty) return;

    final provider = context.read<BookingProvider>();
    final colors = Theme.of(context).colorScheme;
    final result = await provider.parseUserRequest(text);

    if (!mounted || result == null) return;

    final found = await provider.fetchProviders();
    if (!mounted) return;

    if (found) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProviderResultsScreen()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NoProviderScreen()),
      );
    }
  }

  Widget _buildServiceCard(
    BuildContext context,
    Map<String, dynamic> service,
    ColorScheme colors,
    BookingProvider provider,
    double itemWidth,
  ) {
    final name = service['name'] as String;
    final icon = service['icon'] as IconData;

    final primaryText = colors.onSurface;
    final primaryColor = colors.primary;
    final secondaryColor = colors.secondary;
    final mutedFill = colors.mutedFill;
    final borderColor = colors.border;

    return GestureDetector(
      onTap: () {
        final loc = provider.userLocation.isNotEmpty
            ? provider.userLocation
            : 'G-13 Islamabad';
        _searchCtrl.text = '$name needed at $loc';
      },
      child: Container(
        width: itemWidth,
        height: 96,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 0.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: mutedFill,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 18,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                name,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Available',
              style: GoogleFonts.inter(
                fontSize: 8,
                color: secondaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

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

    // Show a styled availability-check loader
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (ctx) => _RebookAvailabilityDialog(
        providerName: booking.providerName,
        serviceType: booking.serviceType,
      ),
    );

    // Fetch the real provider data from Supabase
    ProviderModel providerModel;
    try {
      final data = await supabase
          .from('providers')
          .select()
          .eq('id', booking.providerId)
          .maybeSingle();

      if (data != null) {
        // Build provider model from DB (converting snake_case if necessary, or just mapping fields manually)
        providerModel = ProviderModel(
          id: data['id']?.toString() ?? booking.providerId,
          name: data['name']?.toString() ?? booking.providerName,
          phone: data['phone_number']?.toString() ?? '',
          rating: (data['rating'] as num?)?.toDouble() ?? 4.8,
          distance: '2.5 km', // Location calculations are complex, provide placeholder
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
      // Fallback if DB fetch fails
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

    // Dismiss the loader
    if (mounted) Navigator.of(context, rootNavigator: true).pop();

    if (!mounted) return;

    bp.resetAutoBookingFlags();
    bp.selectedProvider = providerModel;

    // Go directly to ConfirmBookingScreen — skip all AI/search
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

    // Real rating: only from actual user reviews, never dummy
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

    // Define badge text and color based on status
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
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
                    fontSize: 13,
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
                const SizedBox(height: 4),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: isDark
                                ? []
                                : [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'ServiceAI',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: colors.mutedFill,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.location_on,
                              size: 14, color: colors.mutedTextOnGreen),
                          const SizedBox(width: 4),
                          Text(
                            provider.userLocation.isNotEmpty
                                ? provider.userLocation
                                : 'Location',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: colors.mutedTextOnGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Greeting ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${provider.userName.split(' ').first}!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'What service do you need today?',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Search Input ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: isDark
                            ? Border.all(color: colors.border, width: 0.5)
                            : null,
                        boxShadow: isDark
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              maxLines: 5,
                              minLines: 3,
                              style: TextStyle(color: colors.onSurface),
                              decoration: InputDecoration(
                                hintText: 'Type or say what you need...',
                                hintStyle:
                                    TextStyle(color: colors.onSurfaceVariant),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                fillColor: Colors.transparent,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: VoiceInputButton(
                              onListeningStarted: () {
                                // Record cursor position at the moment voice starts
                                final sel = _searchCtrl.selection;
                                int startOffset = sel.isValid && sel.start >= 0
                                    ? sel.start
                                    : _searchCtrl.text.length;

                                // If starting a new voice session and there is already text before the cursor,
                                // ensure we add a full stop and a space first if needed.
                                if (startOffset > 0) {
                                  final currentText = _searchCtrl.text;
                                  final precedingText = currentText.substring(0, startOffset).trimRight();
                                  if (precedingText.isNotEmpty) {
                                    String prefixToAdd = '';
                                    if (precedingText.endsWith('.') || 
                                        precedingText.endsWith('?') || 
                                        precedingText.endsWith('!')) {
                                      prefixToAdd = ' ';
                                    } else {
                                      prefixToAdd = '. ';
                                    }
                                    
                                    // Update the text field with the prefix added
                                    final before = currentText.substring(0, startOffset);
                                    final after = currentText.substring(startOffset);
                                    
                                    // Trim the before text to remove duplicate trailing spaces before prepending
                                    final updatedBefore = precedingText + prefixToAdd;
                                    _searchCtrl.value = TextEditingValue(
                                      text: updatedBefore + after,
                                      selection: TextSelection.collapsed(
                                        offset: updatedBefore.length,
                                      ),
                                    );
                                    startOffset = updatedBefore.length;
                                  }
                                }

                                _voiceInsertOffset = startOffset;
                                _voiceInsertedLength = 0;
                              },
                              onResult: (text) {
                                // Replace only the previously inserted voice text,
                                // keeping everything else (before/after) intact.
                                final current = _searchCtrl.text;
                                final before = current.substring(0, _voiceInsertOffset);
                                final after = current.substring(
                                    (_voiceInsertOffset + _voiceInsertedLength)
                                        .clamp(0, current.length),
                                    current.length);
                                final newText = before + text + after;
                                _voiceInsertedLength = text.length;
                                _searchCtrl.value = TextEditingValue(
                                  text: newText,
                                  selection: TextSelection.collapsed(
                                    offset: _voiceInsertOffset + text.length,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (provider.error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: colors.error.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline,
                                color: colors.error, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                provider.error!,
                                style: TextStyle(
                                    color: colors.error, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: provider.isLoading ? null : _handleSearch,
                        style: provider.isLoading
                            ? ElevatedButton.styleFrom(
                                disabledBackgroundColor: colors.mutedFill,
                                elevation: 0,
                              )
                            : null,
                        child: provider.isLoading
                            ? ThreeDotsLoader(
                                color: colors.primary,
                                size: 12.0,
                              )
                            : const Text('Find Providers'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // ── Popular Services ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Popular Services',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Builder(
                builder: (context) {
                  final double cardPadding = 16.0;
                  final double itemSpacing = 8.0;
                  final itemsPerPage = 8;
                  final pageCount = (_allServices.length / itemsPerPage).ceil();

                  return Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: EdgeInsets.all(cardPadding),
                        height: 250, // Height for 2 rows + padding + spacing
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colors.border.withOpacity(0.4)),
                          boxShadow: Theme.of(context).brightness == Brightness.dark
                              ? []
                              : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.015),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final double availableWidth = constraints.maxWidth;
                            final double itemWidth =
                                (availableWidth - (3 * itemSpacing)) / 4;

                            return PageView.builder(
                              controller: _pageController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentServicePage = index;
                                });
                              },
                              itemCount: pageCount,
                              itemBuilder: (context, pageIndex) {
                                final startIndex = pageIndex * itemsPerPage;
                                final endIndex = (startIndex + itemsPerPage > _allServices.length)
                                    ? _allServices.length
                                    : startIndex + itemsPerPage;
                                final pageItems = _allServices.sublist(startIndex, endIndex);
                                
                                // Split into two rows
                                final row1Count = (pageItems.length > 4) ? 4 : pageItems.length;
                                final row2Count = pageItems.length - row1Count;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: List.generate(row1Count, (index) {
                                        final s = pageItems[index];
                                        final isLast = index == row1Count - 1;
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              right: isLast ? 0 : itemSpacing),
                                          child: _buildServiceCard(
                                              context, s, colors, provider, itemWidth),
                                        );
                                      }),
                                    ),
                                    if (row2Count > 0) const SizedBox(height: 10),
                                    if (row2Count > 0)
                                      Row(
                                        children: List.generate(row2Count, (index) {
                                          final s = pageItems[4 + index];
                                          final isLast = index == row2Count - 1;
                                          return Padding(
                                            padding: EdgeInsets.only(
                                                right: isLast ? 0 : itemSpacing),
                                            child: _buildServiceCard(
                                                context, s, colors, provider, itemWidth),
                                          );
                                        }),
                                      ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Page Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          pageCount,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: _currentServicePage == index ? 24 : 8,
                            decoration: BoxDecoration(
                              color: _currentServicePage == index
                                  ? colors.primary
                                  : colors.primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),

              const SizedBox(height: 32),

              // ── Recent Activity ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Activity',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    if (provider.allBookings.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RecentActivityScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'See All',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: provider.allBookings.isEmpty
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 24, horizontal: 16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: colors.border.withOpacity(0.4)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.history_rounded,
                                size: 40,
                                color:
                                    colors.onSurfaceVariant.withOpacity(0.5)),
                            const SizedBox(height: 12),
                            Text(
                              'No recent activity yet',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colors.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Book your first service to see it here!',
                              style: TextStyle(
                                color: colors.onSurfaceVariant.withOpacity(0.8),
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: provider.allBookings.take(3).map((booking) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildRecentActivityCard(
                                context, booking, colors, provider),
                          );
                        }).toList(),
                      )
                        .animate()
                        .fadeIn(duration: 500.ms, delay: 100.ms)
                        .slideY(begin: 0.05),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Rebook Availability Loader Dialog ───────────────────────────────────────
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
              // Pulsing icon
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
