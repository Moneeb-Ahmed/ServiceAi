import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../models/provider_model.dart';
import '../widgets/price_breakdown_card.dart';
import '../widgets/three_dots_loader.dart';
import 'booking_receipt_screen.dart';

class ConfirmBookingScreen extends StatefulWidget {
  final ProviderModel providerModel;
  final bool isRebook;

  const ConfirmBookingScreen({
    super.key,
    required this.providerModel,
    this.isRebook = false,
  });

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedDate;
  String? _selectedTime;
  bool _sendWhatsapp = true;

  late AnimationController _progressController;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  /// Resolves relative date strings from AI ("tomorrow", "today", "day after tomorrow",
  /// "next week") into a formatted date string like "19 May 2026".
  String _resolveDate(String? rawDate) {
    final now = DateTime.now();
    if (rawDate == null || rawDate.isEmpty) {
      return '${now.day} ${_months[now.month - 1]} ${now.year}';
    }
    final lower = rawDate.toLowerCase().trim();
    if (lower == 'not specified' || lower == 'unknown' || lower == 'null') {
      return '${now.day} ${_months[now.month - 1]} ${now.year}';
    }
    if (lower == 'today') {
      return '${now.day} ${_months[now.month - 1]} ${now.year}';
    }
    if (lower == 'tomorrow') {
      final tomorrow = now.add(const Duration(days: 1));
      return '${tomorrow.day} ${_months[tomorrow.month - 1]} ${tomorrow.year}';
    }
    if (lower.contains('day after tomorrow') ||
        lower.contains('parson') ||
        lower.contains('परसों')) {
      final dat = now.add(const Duration(days: 2));
      return '${dat.day} ${_months[dat.month - 1]} ${dat.year}';
    }
    if (lower.contains('next week')) {
      final nextWeek = now.add(const Duration(days: 7));
      return '${nextWeek.day} ${_months[nextWeek.month - 1]} ${nextWeek.year}';
    }
    // Already a formatted date — return as-is
    return rawDate;
  }

  @override
  void initState() {
    super.initState();
    final parsed = context.read<BookingProvider>().parsedRequest;
    final bp = context.read<BookingProvider>();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    if (widget.isRebook) {
      _selectedDate = null;
      bp.isConfirmAutoBookCancelled = true;
    } else {
      _selectedDate = _resolveDate(parsed?.date);
    }

    if (parsed != null &&
        parsed.time != null &&
        parsed.time!.isNotEmpty &&
        parsed.time!.toLowerCase() != 'not specified' &&
        parsed.time!.toLowerCase() != 'unknown') {
      _selectedTime = parsed.time;
    } else {
      final inOneHour = DateTime.now().add(const Duration(hours: 1));
      final tod = TimeOfDay.fromDateTime(inOneHour);
      final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
      final minute = tod.minute.toString().padLeft(2, '0');
      final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
      _selectedTime = '$hour:$minute $period';
    }

    if (!widget.isRebook && !bp.isConfirmAutoBookCancelled) {
      _progressController.reverse(from: 1.0);
      _progressController.addStatusListener((status) {
        if (status == AnimationStatus.dismissed) {
          _autoConfirm();
        }
      });
    }
  }

  void _autoConfirm() {
    final bp = context.read<BookingProvider>();
    if (bp.isConfirmAutoBookCancelled) return;
    _handleConfirm();
  }

  void _cancelTimer() {
    _progressController.stop();
    final bp = context.read<BookingProvider>();
    bp.isConfirmAutoBookCancelled = true;
    bp.isResultsAutoBookCancelled = true;
    bp.notifyListeners();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm() async {
    _cancelTimer();
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time!')),
      );
      return;
    }

    final bp = context.read<BookingProvider>();
    final booking = await bp.confirmBooking(
      widget.providerModel,
      _selectedDate!,
      _selectedTime!,
      sendWhatsappMsg: _sendWhatsapp,
    );

    if (booking != null && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const BookingReceiptScreen()),
        (route) => route.isFirst,
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    _cancelTimer();
    final colors = Theme.of(context).colorScheme;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colors.brightness == Brightness.dark
                ? ColorScheme.dark(
                    primary: colors.primary,
                    onPrimary: colors.onPrimary,
                    surface: colors.surface,
                    onSurface: colors.onSurface,
                  )
                : ColorScheme.light(
                    primary: colors.primary,
                    onPrimary: Colors.white,
                    surface: colors.surface,
                    onSurface: colors.onSurface,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      setState(() {
        _selectedDate =
            "${picked.day} ${months[picked.month - 1]} ${picked.year}";
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    _cancelTimer();
    final colors = Theme.of(context).colorScheme;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: colors.brightness == Brightness.dark
                ? ColorScheme.dark(
                    primary: colors.primary,
                    onPrimary: colors.onPrimary,
                    surface: colors.surface,
                    onSurface: colors.onSurface,
                  )
                : ColorScheme.light(
                    primary: colors.primary,
                    onPrimary: Colors.white,
                    surface: colors.surface,
                    onSurface: colors.onSurface,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      if (mounted) {
        setState(() {
          _selectedTime = picked.format(context);
        });
      }
    }
  }

  Widget _buildAutoBookingBanner(BookingProvider provider, ColorScheme colors) {
    if (provider.isConfirmAutoBookCancelled) return const SizedBox.shrink();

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
                          'Confirming booking automatically in $secondsLeft seconds...',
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
    final bp = context.watch<BookingProvider>();
    final p = widget.providerModel;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Confirm Booking',
          style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        iconTheme: IconThemeData(color: colors.onSurface),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAutoBookingBanner(bp, colors),
            // Provider Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.mutedFill,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                        style: TextStyle(
                            fontSize: 20,
                            color: colors.mutedTextOnGreen,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          p.specialization,
                          style: TextStyle(
                            fontSize: 13,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle, color: colors.primary),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Date & Time
            Text(
              'Date & Time',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey('date_$_selectedDate'),
                    initialValue: _selectedDate ?? 'Select Date',
                    readOnly: true,
                    onTap: () => _selectDate(context),
                    decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.calendar_today, size: 18)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: ValueKey('time_$_selectedTime'),
                    initialValue: _selectedTime ?? '10:00 AM',
                    readOnly: true,
                    onTap: () => _selectTime(context),
                    decoration: const InputDecoration(
                        labelText: 'Time',
                        prefixIcon: Icon(Icons.access_time, size: 18)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Price Breakdown
            PriceBreakdownCard(
                breakdown: p.priceBreakdown, total: p.estimatedPrice),
            const SizedBox(height: 24),

            // Notification pref
            SwitchListTile(
              value: _sendWhatsapp,
              onChanged: (v) {
                _cancelTimer();
                setState(() => _sendWhatsapp = v);
              },
              title: Text(
                'Send updates on WhatsApp',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colors.onSurface),
              ),
              activeColor: colors.primary,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
            if (_sendWhatsapp) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? const Color(0xFF431407) 
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? const Color(0xFF7C2D12) 
                        : const Color(0xFFFFEDD5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined, 
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? const Color(0xFFFDBA74) 
                          : const Color(0xFFF97316),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Reminder will be sent 1 hour before via WhatsApp',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? const Color(0xFFFFEDD5) 
                              : const Color(0xFF9A3412),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),

            // Error
            if (bp.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  bp.error!,
                  style: TextStyle(color: colors.error, fontSize: 13),
                ),
              ),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: bp.isLoading
                        ? null
                        : () {
                            _cancelTimer();
                            Navigator.of(context).pop();
                          },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error.withOpacity(0.5)),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: bp.isLoading ? null : _handleConfirm,
                    style: bp.isLoading
                        ? ElevatedButton.styleFrom(
                            disabledBackgroundColor: colors.mutedFill,
                            elevation: 0,
                          )
                        : null,
                    child: bp.isLoading
                        ? ThreeDotsLoader(color: colors.primary, size: 12.0)
                        : const Text('Confirm Booking'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
