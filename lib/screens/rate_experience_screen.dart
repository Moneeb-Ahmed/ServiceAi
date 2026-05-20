import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_shell.dart';
import '../providers/booking_provider.dart';
import '../models/review_model.dart';
import 'report_issue_screen.dart';

class RateExperienceScreen extends StatefulWidget {
  const RateExperienceScreen({super.key});

  @override
  State<RateExperienceScreen> createState() => _RateExperienceScreenState();
}

class _RateExperienceScreenState extends State<RateExperienceScreen> {
  int _rating = 0;
  final Set<String> _selectedTags = {};
  final _tags = [
    'Punctual & Polite',
    'Highly Professional',
    'Excellent Quality',
    'Clean & Tidy',
    'Great Communication',
    'Quick & Efficient'
  ];
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  String _getMonthName(int month) {
    const months = [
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
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
            'Give Rating',
            style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18),
          ),
          iconTheme: IconThemeData(color: colors.onSurface),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'How was your experience?',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    onPressed: () => setState(() => _rating = i + 1),
                    icon: Icon(
                      i < _rating ? Icons.star : Icons.star_border,
                      color: colors.warning,
                      size: 40,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _tags.map((tag) {
                  final isSel = _selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: isSel,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedTags.add(tag);
                        } else {
                          _selectedTags.remove(tag);
                        }
                      });
                    },
                    backgroundColor: colors.surface,
                    selectedColor: colors.primary.withOpacity(0.08),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: isSel
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                    ),
                    side:
                        BorderSide(color: isSel ? colors.primary : colors.border, width: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _commentCtrl,
                maxLines: 3,
                style: TextStyle(color: colors.onSurface),
                decoration: const InputDecoration(
                    hintText: 'Any more details? (optional)'),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final bp = context.read<BookingProvider>();
                        final booking = bp.currentBooking ??
                            (bp.allBookings.isNotEmpty
                                ? bp.allBookings.first
                                : null);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReportIssueScreen(
                              bookingId: booking?.bookingId,
                              providerName: booking?.providerName,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.error,
                        side: BorderSide(color: colors.error),
                      ),
                      child: const Text('Had an Issue?'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _rating == 0
                          ? null
                          : () async {
                              final bp = context.read<BookingProvider>();
                              final booking = bp.currentBooking ??
                                  (bp.allBookings.isNotEmpty
                                      ? bp.allBookings.first
                                      : null);
                              final providerName =
                                  booking?.providerName ?? 'Service Provider';
                              final serviceType =
                                  booking?.serviceType ?? 'Home Service';
  
                              final tagsComment = _selectedTags.isNotEmpty
                                  ? '[${_selectedTags.join(', ')}] '
                                  : '';
                              final commentText = _commentCtrl.text.trim();
                              final fullComment =
                                  '$tagsComment$commentText'.trim();
  
                              await bp.saveReview(
                                ReviewModel(
                                  providerName: providerName,
                                  serviceType: serviceType,
                                  rating: _rating,
                                  comment: fullComment,
                                  date:
                                      '${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}',
                                ),
                                tags: _selectedTags.toList(),
                              );
  
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Review submitted. Thank you!')),
                                );
  
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                      builder: (_) => const BottomNavShell()),
                                  (route) => false,
                                );
                              }
                            },
                      child: const Text('Submit'),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
