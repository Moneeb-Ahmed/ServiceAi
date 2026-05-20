import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../models/booking_model.dart';
import '../theme/app_theme.dart';

class ReceiptScreen extends StatefulWidget {
  final BookingModel booking;

  const ReceiptScreen({super.key, required this.booking});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  bool _isDownloading = false;

  final GlobalKey _receiptKey = GlobalKey();
  static const _channel = MethodChannel('com.example.ai_sekhoo_geoo/gallery');

  Future<void> _downloadReceipt() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      // Small delay to ensure any transient layouts or keyboard dismissals are settled
      await Future.delayed(const Duration(milliseconds: 100));

      final boundary = _receiptKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw Exception('Receipt boundary rendering context not found');

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Failed to generate receipt image data');
      final pngBytes = byteData.buffer.asUint8List();

      final success = await _channel.invokeMethod<bool>('saveImageToGallery', {
        'bytes': pngBytes,
        'filename': 'receipt_${widget.booking.bookingId}.png',
      });

      if (!mounted) return;

      if (success == true) {
        final colors = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: colors.secondary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Receipt saved to gallery successfully!',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        throw Exception('Gallery save operation returned failure');
      }
    } catch (e) {
      if (!mounted) return;
      final colors = Theme.of(context).colorScheme;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Download failed: ${e.toString().replaceAll('Exception: ', '')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Receipt'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: RepaintBoundary(
                  key: _receiptKey,
                  child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.border.withOpacity(0.4)),
                    boxShadow: [
                      if (!isDark)
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        )
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Icon(
                        widget.booking.status == 'Completed'
                            ? Icons.check_circle_outline
                            : widget.booking.status == 'Cancelled'
                                ? Icons.cancel_outlined
                                : Icons.receipt_long_outlined,
                        size: 38,
                        color: widget.booking.status == 'Completed'
                            ? colors.secondary
                            : widget.booking.status == 'Cancelled'
                                ? colors.error
                                : colors.primary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Booking Receipt',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ID: ${widget.booking.bookingId}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),

                      // Details
                      _buildDetailRow('Service', widget.booking.serviceType, colors),
                      const SizedBox(height: 10),
                      _buildDetailRow('Provider', widget.booking.providerName, colors),
                      const SizedBox(height: 10),
                      _buildDetailRow('Date', widget.booking.date, colors),
                      const SizedBox(height: 10),
                      _buildDetailRow('Time', widget.booking.time, colors),
                      const SizedBox(height: 10),
                      _buildDetailRow('Status', widget.booking.status, colors,
                          valueColor: widget.booking.status == 'Completed'
                              ? colors.secondary
                              : widget.booking.status == 'Cancelled'
                                  ? colors.error
                                  : colors.primary),

                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),

                      // Price Breakdown
                      if (widget.booking.priceBreakdown.isNotEmpty) ...[
                        Text(
                          'Payment Details',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...widget.booking.priceBreakdown.entries.map((e) {
                          if (e.key.toLowerCase() == 'total') {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _buildDetailRow(
                              _formatKey(e.key),
                              'PKR ${e.value}',
                              colors,
                            ),
                          );
                        }),
                        const Divider(),
                        const SizedBox(height: 10),
                      ],

                      // Total
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            'PKR ${widget.booking.price}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ),
            ),
            
            // Bottom Buttons Row
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  ),
                  if (widget.booking.status == 'Completed') ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _isDownloading ? null : _downloadReceipt,
                          icon: _isDownloading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download, size: 18),
                          label: Text(_isDownloading ? 'Saving...' : 'Download'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, ColorScheme colors,
      {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  String _formatKey(String key) {
    if (key.isEmpty) return '';
    final formatted = key.replaceAll(RegExp(r'(?=[A-Z])'), ' ');
    return formatted[0].toUpperCase() + formatted.substring(1);
  }
}
