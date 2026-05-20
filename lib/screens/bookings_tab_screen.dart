import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import 'booking_status_screen.dart';
import 'receipt_screen.dart';

class BookingsTabScreen extends StatelessWidget {
  const BookingsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final bookings = provider.allBookings;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'My Bookings',
          style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        automaticallyImplyLeading: false,
      ),
      body: bookings.isEmpty
          ? Center(
              child: Text(
                'No bookings made yet.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: bookings.length,
              itemBuilder: (context, i) {
                final b = bookings[i];
                final isActive =
                    b.status != 'Completed' && b.status != 'Cancelled';

                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ReceiptScreen(booking: b),
                      ),
                    );
                  },
                  child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? colors.mutedFill
                                  : colors.border.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isActive ? 'Active' : b.status,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isActive
                                    ? colors.mutedTextOnGreen
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            b.date,
                            style: TextStyle(
                                fontSize: 12, color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        b.serviceType,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${b.providerName} • ${b.time}',
                        style: TextStyle(
                            fontSize: 13, color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      if (isActive)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      backgroundColor: colors.surface,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16)),
                                      title: Text('Cancel Booking',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: colors.onSurface)),
                                      content: Text(
                                          'Are you sure you want to cancel this booking?',
                                          style: TextStyle(
                                              color: colors.onSurface)),
                                      actionsPadding: const EdgeInsets.fromLTRB(
                                          16, 8, 16, 16),
                                      actions: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () =>
                                                    Navigator.pop(c, false),
                                                style: OutlinedButton.styleFrom(
                                                  side: BorderSide(
                                                      color: colors.border),
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 12),
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12)),
                                                ),
                                                child: Text('No',
                                                    style: TextStyle(
                                                        color: colors.onSurface,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: ElevatedButton(
                                                onPressed: () =>
                                                    Navigator.pop(c, true),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: colors.error,
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 12),
                                                  shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12)),
                                                ),
                                                child: const Text('Yes, Cancel',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('Cancelling booking...')),
                                    );
                                    final success =
                                        await provider.updateBookingStatus(
                                            b.bookingId, 'Cancelled');
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .hideCurrentSnackBar();
                                      if (success) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Booking cancelled successfully and updated in sheet!'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Status updated locally. Sheet update pending.'),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  // Set this booking as the active tracking booking
                                  provider.setCurrentBookingForTracking(b);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const BookingStatusScreen()),
                                  );
                                },
                                child: const Text('Track'),
                              ),
                            ),
                          ],
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: colors.mutedFill
                                .withOpacity(isDark ? 0.3 : 0.5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              b.status == 'Cancelled'
                                  ? 'Cancelled'
                                  : 'Completed',
                              style: TextStyle(
                                color: b.status == 'Cancelled'
                                    ? colors.error
                                    : colors.mutedTextOnGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                    ],
                  ),
                ),
              );
            },
            ),
    );
  }
}
