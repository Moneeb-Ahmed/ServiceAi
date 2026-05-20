import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import 'report_issue_screen.dart';

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final reviews = provider.myReviews;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'My Reviews',
          style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        iconTheme: IconThemeData(color: colors.onSurface),
      ),
      body: reviews.isEmpty
          ? Center(
              child: Text(
                'No reviews yet.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: reviews.length,
              itemBuilder: (context, i) {
                final r = reviews[i];
                return _reviewCard(
                  context,
                  colors: colors,
                  provider: r.providerName,
                  service: r.serviceType,
                  rating: r.rating,
                  comment: r.comment,
                  date: r.date,
                  hasDispute: r.hasDispute,
                );
              },
            ),
    );
  }

  Widget _reviewCard(
    BuildContext context, {
    required ColorScheme colors,
    required String provider,
    required String service,
    required int rating,
    required String comment,
    required String date,
    bool hasDispute = false,
  }) {
    // Parse tags from comment if comment starts with brackets (e.g. [Quick, Professional])
    final List<String> displayTags = [];
    String cleanComment = comment;

    final regex = RegExp(r'^\[(.*?)\]');
    final match = regex.firstMatch(comment);
    if (match != null) {
      final tagsStr = match.group(1) ?? '';
      if (tagsStr.isNotEmpty) {
        displayTags.addAll(
          tagsStr.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty),
        );
      }
      cleanComment = comment.replaceFirst(regex, '').trim();
    }

    return Container(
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
              Text(
                provider,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: colors.onSurface),
              ),
              Row(
                children: List.generate(
                    5,
                    (i) => Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          size: 14,
                          color: colors.warning,
                        )),
              )
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$service • $date',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
          ),
          if (displayTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: displayTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.primary.withOpacity(0.2),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (cleanComment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              cleanComment,
              style:
                  TextStyle(fontSize: 13, height: 1.4, color: colors.onSurface),
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ReportIssueScreen(
                    providerName: provider,
                  ),
                ),
              ),
              child: Text('Report Issue',
                  style: TextStyle(
                      color: colors.error, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}
