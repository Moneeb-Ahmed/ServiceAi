import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../widgets/bottom_nav_shell.dart';
import 'booking_status_screen.dart';

class BookingReceiptScreen extends StatelessWidget {
  const BookingReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final booking = provider.currentBooking;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
        child: const Scaffold(
            body: Center(child: Text('Error: No booking found.'))),
      );
    }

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
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Success Animation placeholder
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child:
                      Icon(Icons.check_circle, size: 60, color: colors.primary),
                ).animate().scale(
                    delay: 200.ms, duration: 500.ms, curve: Curves.easeOutBack),
  
                const SizedBox(height: 24),
                Text(
                  'Booking Confirmed!',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
  
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.mutedFill,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'ID: ${booking.bookingId}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.mutedTextOnGreen),
                  ),
                ).animate().fadeIn(delay: 800.ms),
  
                const SizedBox(height: 40),
  
                // Details Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                    boxShadow: isDark
                        ? []
                        : [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4))
                          ],
                  ),
                  child: Column(
                    children: [
                      _row('Provider', booking.providerName, colors),
                      Divider(height: 30, color: colors.border),
                      _row('Service', booking.serviceType, colors),
                      Divider(height: 30, color: colors.border),
                      _row('Date', booking.date, colors),
                      Divider(height: 30, color: colors.border),
                      _row('Time', booking.time, colors),
                      Divider(height: 30, color: colors.border),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Price',
                              style: TextStyle(
                                  color: colors.onSurfaceVariant, fontSize: 14)),
                          Text('PKR ${booking.price}',
                              style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.1, end: 0),
  
                const SizedBox(height: 24),
  
                if (booking.whatsappSentToUser)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.mutedFill.withOpacity(0.3)
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color:
                              isDark ? colors.mutedFill : Colors.green.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.message,
                            color: isDark
                                ? colors.mutedTextOnGreen
                                : Colors.green.shade700,
                            size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'WhatsApp sent',
                          style: TextStyle(
                            color: isDark
                                ? colors.mutedTextOnGreen
                                : Colors.green.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 1200.ms),
  
                const SizedBox(height: 48),
  
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Go directly to the live tracking screen
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                            builder: (_) => const BookingStatusScreen()),
                        (route) => false,
                      );
                    },
                    child: const Text('Track Booking'),
                  ),
                ).animate().fadeIn(delay: 1400.ms),
  
                const SizedBox(height: 12),
  
                TextButton(
                  onPressed: () {
                    provider.resetSession();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const BottomNavShell()),
                      (route) => false,
                    );
                  },
                  child: Text('Back to Home',
                      style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.bold)),
                ).animate().fadeIn(delay: 1600.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, ColorScheme colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14)),
        Text(value,
            style: TextStyle(
                color: colors.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}
