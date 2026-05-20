import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../theme/app_theme.dart';
import 'provider_results_screen.dart';
import '../widgets/three_dots_loader.dart';
class NoProviderScreen extends StatelessWidget {
  const NoProviderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'No Provider Found',
          style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 18),
        ),
        iconTheme: IconThemeData(color: colors.onSurface),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: colors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off, color: colors.error, size: 40),
            ),
            const SizedBox(height: 24),
            Text(
              'Sorry!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              provider.noProviderReason ??
                  'No providers are available in your area at this time.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 48),

            // Options
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: provider.isLoading ? null : () async {
                  final ok = await provider.fetchProviders(
                    overrideLocation: 'Islamabad', // demo wider search
                  );
                  if (ok && context.mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                          builder: (_) => const ProviderResultsScreen()),
                    );
                  }
                },
                style: provider.isLoading
                    ? ElevatedButton.styleFrom(
                        disabledBackgroundColor: colors.mutedFill,
                        elevation: 0,
                      )
                    : null,
                child: provider.isLoading 
                    ? ThreeDotsLoader(color: colors.primary, size: 12.0)
                    : const Text('Search Nearby (Wider Area)'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
