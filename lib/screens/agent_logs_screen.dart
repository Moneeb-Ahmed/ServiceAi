import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../models/booking_model.dart';
import '../widgets/agent_log_tile.dart';

class AgentLogsScreen extends StatefulWidget {
  final BookingModel? booking;
  final String? sessionId;

  const AgentLogsScreen({
    super.key,
    this.booking,
    this.sessionId,
  });

  @override
  State<AgentLogsScreen> createState() => _AgentLogsScreenState();
}

class _AgentLogsScreenState extends State<AgentLogsScreen> {
  BookingModel? _selectedBooking;

  @override
  void initState() {
    super.initState();
    final bp = context.read<BookingProvider>();

    if (widget.booking != null) {
      _selectedBooking = widget.booking;
    } else if (widget.sessionId != null) {
      _selectedBooking = bp.allBookings.firstWhere(
        (b) => b.sessionId == widget.sessionId,
        orElse: () =>
            bp.allBookings.isNotEmpty ? bp.allBookings.first : null as dynamic,
      );
    } else {
      if (bp.allBookings.length == 1) {
        _selectedBooking = bp.allBookings.first;
      }
    }

    Future.microtask(() {
      if (mounted) {
        final targetSessId = _selectedBooking?.sessionId ?? bp.sessionId;
        bp.fetchAgentLogs(overrideSessionId: targetSessId);
      }
    });
  }

  void _selectBooking(BookingModel booking) {
    setState(() {
      _selectedBooking = booking;
    });
    context
        .read<BookingProvider>()
        .fetchAgentLogs(overrideSessionId: booking.sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final bookings = provider.allBookings;
    final showHistoryList = _selectedBooking == null && bookings.length > 1;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: _buildLeading(showHistoryList, bookings.length),
        title: Text(
          showHistoryList ? 'Select AI Booking' : 'AI Agent Reasoning',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: colors.onSurface),
        ),
        iconTheme: IconThemeData(color: colors.onSurface),
      ),
      body: showHistoryList
          ? _buildHistoryList(bookings, colors)
          : _buildLogsDetail(provider, colors),
    );
  }

  Widget? _buildLeading(bool showHistoryList, int bookingsLength) {
    if (!showHistoryList &&
        bookingsLength > 1 &&
        widget.booking == null &&
        widget.sessionId == null) {
      return IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          setState(() {
            _selectedBooking = null;
          });
        },
      );
    }
    return null;
  }

  Widget _buildHistoryList(List<BookingModel> bookings, ColorScheme colors) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      itemBuilder: (context, i) {
        final b = bookings[i];
        return GestureDetector(
          onTap: () => _selectBooking(b),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
            ),
            child: Row(
              children: [
                // Icon Avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.mutedFill,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      b.providerName.isNotEmpty
                          ? b.providerName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.mutedTextOnGreen,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            b.serviceType,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.mutedFill,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.memory,
                                    size: 10, color: colors.mutedTextOnGreen),
                                const SizedBox(width: 4),
                                Text(
                                  'AI Picked',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: colors.mutedTextOnGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        b.providerName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${b.date} • ${b.time}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.chevron_right,
                  color: colors.border,
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(delay: Duration(milliseconds: 100 * i))
              .slideY(begin: 0.1, end: 0),
        );
      },
    );
  }

  Widget _buildLogsDetail(BookingProvider provider, ColorScheme colors) {
    final logs = provider.agentLogs;
    final int totalTime = logs.fold(0, (sum, log) => sum + log.timeTakenMs);
    final targetSessionId = _selectedBooking?.sessionId ?? provider.sessionId;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (provider.isLoading && logs.isEmpty) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    if (logs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.memory_outlined,
                  size: 64, color: colors.onSurfaceVariant.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(
                'No logs available.',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'There are no AI agent logs captured for this booking history.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Session Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: colors.mutedFill,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(
                  'ID: $targetSessionId',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colors.mutedTextOnGreen),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.mutedFill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  'Total: ${totalTime}ms',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colors.mutedTextOnGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Provider Info Card (if selected)
          if (_selectedBooking != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.mutedFill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person,
                        color: colors.mutedTextOnGreen, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedBooking!.providerName,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: colors.onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_selectedBooking!.serviceType} • ${_selectedBooking!.date}',
                          style: TextStyle(
                              fontSize: 12, color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
          ],

          // Timeline Title
          Text(
            'Execution Pipeline',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // Timeline List
          ...List.generate(logs.length, (i) {
            final log = logs[i];
            final isLast = i == logs.length - 1;
            return AgentLogTile(
              log: log,
              index: i,
              dotColor: _getColorForAgent(log.agent, colors),
              isLast: isLast,
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 150 * i))
                .slideX(begin: 0.08, end: 0);
          }),

          const SizedBox(height: 32),

          // Detailed explanation card if available
          if (provider.selectionReasoning != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.primary, width: 1.5),
                boxShadow: isDark
                    ? []
                    : [
                        BoxShadow(
                          color: colors.primary.withOpacity(0.04),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.stars, color: colors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Why Chosen?',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: colors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    provider.selectionReasoning!,
                    style: TextStyle(
                        fontSize: 13, height: 1.55, color: colors.onSurface),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),
        ],
      ),
    );
  }

  Color _getColorForAgent(String agent, ColorScheme colors) {
    final a = agent.toLowerCase();
    if (a.contains('intent') || a.contains('parser'))
      return Colors.blue.shade600;
    if (a.contains('discovery') || a.contains('fetch'))
      return Colors.teal.shade500;
    if (a.contains('rank') || a.contains('scoring'))
      return Colors.orange.shade600;
    if (a.contains('book')) return Colors.purple.shade500;
    if (a.contains('follow')) return Colors.grey.shade600;
    return colors.primary;
  }
}
