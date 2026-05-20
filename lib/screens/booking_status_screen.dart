import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../widgets/bottom_nav_shell.dart';
import 'rate_experience_screen.dart';

class BookingStatusScreen extends StatelessWidget {
  const BookingStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    // Use currentBooking first (fresh booking), then fall back to allBookings
    final booking = provider.currentBooking ??
        (provider.allBookings.isNotEmpty ? provider.allBookings.first : null);
    final colors = Theme.of(context).colorScheme;

    if (booking == null) {
      return PopScope(
        canPop: Navigator.of(context).canPop(),
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (didPop) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const BottomNavShell()),
            (route) => false,
          );
        },
        child: Scaffold(
          appBar: AppBar(
            leading: Navigator.of(context).canPop()
                ? null
                : IconButton(
                    icon: Icon(Icons.arrow_back, color: colors.onSurface),
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const BottomNavShell()),
                        (route) => false,
                      );
                    },
                  ),
            title: Text(
              'Track Booking',
              style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
            iconTheme: IconThemeData(color: colors.onSurface),
          ),
          body: Center(
            child: Text(
              'No active bookings.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
            ),
          ),
        ),
      );
    }

    final currentIndex =
        BookingProvider.statusSteps.indexOf(provider.bookingStatus);

    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BottomNavShell()),
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          leading: Navigator.of(context).canPop()
              ? null
              : IconButton(
                  icon: Icon(Icons.arrow_back, color: colors.onSurface),
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const BottomNavShell()),
                      (route) => false,
                    );
                  },
                ),
          title: Text(
            'Live Status',
            style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
          iconTheme: IconThemeData(color: colors.onSurface),
          actions: [
            IconButton(
              icon: Icon(Icons.home_outlined, color: colors.onSurface),
              tooltip: 'Home',
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const BottomNavShell()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        color: colors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child:
                          Icon(Icons.handyman, color: colors.primary, size: 26),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.providerName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            '${booking.serviceType} • ${booking.date} at ${booking.time}',
                            style: TextStyle(
                                color: colors.onSurfaceVariant, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    // WhatsApp badge
                    if (booking.whatsappSentToUser)
                      Tooltip(
                        message: 'WhatsApp sent',
                        child:
                            Icon(Icons.message, color: colors.primary, size: 20),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Booking Status',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: BookingProvider.statusSteps.length,
                  itemBuilder: (context, i) {
                    final step = BookingProvider.statusSteps[i];
                    final isPast = i < currentIndex;
                    final isCurrent = i == currentIndex;
                    final color =
                        isPast || isCurrent ? colors.primary : colors.border;
  
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: isPast
                                    ? colors.primary
                                    : (isCurrent
                                        ? colors.primary.withOpacity(0.15)
                                        : colors.surface),
                                shape: BoxShape.circle,
                                border: Border.all(color: color, width: 2),
                              ),
                              child: isPast
                                  ? Icon(Icons.check,
                                      size: 16, color: colors.onPrimary)
                                  : (isCurrent
                                      ? Center(
                                          child: Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                  color: colors.primary,
                                                  shape: BoxShape.circle)))
                                      : null),
                            ),
                            if (i < BookingProvider.statusSteps.length - 1)
                              Container(width: 2, height: 44, color: color),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isCurrent
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isPast || isCurrent
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                              if (isCurrent)
                                Text(
                                  _stepSubtitle(step),
                                  style: TextStyle(
                                      fontSize: 12, color: colors.primary),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (provider.bookingStatus != 'Completed')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      provider.simulateNextStatus();
                      if (provider.isBookingComplete) {
                        Future.delayed(const Duration(milliseconds: 1500), () {
                          if (context.mounted) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                  builder: (_) => const RateExperienceScreen()),
                            );
                          }
                        });
                      }
                    },
                    child: const Text('Next Step (Simulate)'),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                          builder: (_) => const BottomNavShell(initialIndex: 1)),
                      (route) => false,
                    );
                  },
                  child: const Text('My Bookings'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _stepSubtitle(String step) {
    switch (step) {
      case 'Confirmed':
        return 'Your booking has been placed';
      case 'Provider Notified':
        return 'Provider received your booking via WhatsApp';
      case 'Service Started':
        return 'Provider is on the way';
      case 'Completed':
        return 'Service completed successfully';
      default:
        return '';
    }
  }
}
