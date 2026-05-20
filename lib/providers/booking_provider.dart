import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/parsed_request.dart';
import '../models/provider_model.dart';
import '../models/booking_model.dart';
import '../models/agent_log.dart';
import '../models/review_model.dart';
import '../models/alert_model.dart';
import '../services/api_service.dart';
import '../main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookingProvider extends ChangeNotifier {
  // ── Session ──────────────────────────────────────────────────────────────
  String sessionId = 'S${DateTime.now().millisecondsSinceEpoch}';

  // ── User ─────────────────────────────────────────────────────────────────
  String userName = '';
  String userPhone = '';
  String userLocation = '';

  // ── Flow state ───────────────────────────────────────────────────────────
  ParsedRequest? parsedRequest;
  List<ProviderModel> providers = [];
  ProviderModel? selectedProvider;
  BookingModel? currentBooking;
  List<AgentLog> agentLogs = [];
  List<BookingModel> allBookings = [];
  List<ReviewModel> myReviews = [];
  List<AlertModel> myAlerts = [];
  String? selectionReasoning;
  String? noProviderReason;

  // ── UI state ─────────────────────────────────────────────────────────────
  bool isLoading = false;
  String? error;
  bool isListening = false;
  String voiceText = '';

  // ── Auto-Booking state ───────────────────────────────────────────────────
  bool isResultsAutoBookCancelled = false;
  bool isConfirmAutoBookCancelled = false;

  void resetAutoBookingFlags() {
    isResultsAutoBookCancelled = false;
    isConfirmAutoBookCancelled = false;
    notifyListeners();
  }

  void cancelResultsAutoBook() {
    isResultsAutoBookCancelled = true;
    notifyListeners();
  }

  void cancelConfirmAutoBook() {
    isConfirmAutoBookCancelled = true;
    isResultsAutoBookCancelled = true;
    notifyListeners();
  }

  // ── Status stepper ───────────────────────────────────────────────────────
  static const List<String> statusSteps = [
    'Confirmed',
    'Provider Notified',
    'Service Started',
    'Completed',
  ];
  String bookingStatus = 'Confirmed';

  // ── SharedPreferences ─────────────────────────────────────────────────────
  RealtimeChannel? _bookingsSubscription;

  void _setupRealtime() {
    if (userPhone.isEmpty) return;

    _bookingsSubscription?.unsubscribe();

    _bookingsSubscription = supabase
        .channel('public:bookings')
        .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'bookings',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_phone',
              value: userPhone,
            ),
            callback: (payload) {
              loadBookings();
            })
        .subscribe();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString('user_name') ?? '';
    userPhone = prefs.getString('user_phone') ?? '';
    userLocation = prefs.getString('user_location') ?? '';
    await loadReviewsAndAlerts();
    await loadBookings();
    _setupRealtime();
  }

  Future<void> loadBookings() async {
    if (userPhone.isEmpty) {
      allBookings = [];
      notifyListeners();
      return;
    }

    try {
      final data = await supabase
          .from('bookings')
          .select('*, providers(rating)')
          .eq('user_phone', userPhone)
          .order('created_at', ascending: false);

      allBookings = data.map((b) => BookingModel.fromJson(b)).toList();
    } catch (e) {
      debugPrint('Error loading bookings from Supabase: $e');
      // Fallback to user-specific local cache only (namespaced by phone)
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'my_bookings_$userPhone';
      final bookingsRaw = prefs.getStringList(cacheKey);
      if (bookingsRaw != null) {
        allBookings = bookingsRaw
            .map((b) =>
                BookingModel.fromJson(jsonDecode(b) as Map<String, dynamic>))
            .toList();
      } else {
        allBookings = [];
      }
    }
    notifyListeners();
  }

  Future<void> saveBooking(BookingModel booking) async {
    allBookings.insert(0, booking);
    notifyListeners();

    if (userPhone.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'my_bookings_$userPhone';
      final bookingsRaw = allBookings.map((b) => jsonEncode(b.toJson())).toList();
      await prefs.setStringList(cacheKey, bookingsRaw);
    }
  }

  Future<void> saveAllBookingsLocally() async {
    if (userPhone.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'my_bookings_$userPhone';
    final bookingsRaw = allBookings.map((b) => jsonEncode(b.toJson())).toList();
    await prefs.setStringList(cacheKey, bookingsRaw);
  }

  Future<void> loadReviewsAndAlerts() async {
    if (userPhone.isNotEmpty) {
      try {
        final reviewsData = await supabase
            .from('reviews')
            .select()
            .eq('user_phone', userPhone)
            .order('created_at', ascending: false);

        myReviews = reviewsData.map((r) => ReviewModel.fromJson(r)).toList();
      } catch (e) {
        debugPrint('Error loading reviews from Supabase: $e');
        // Fallback to user-specific local cache (namespaced by phone)
        final prefs = await SharedPreferences.getInstance();
        final reviewsRaw = prefs.getStringList('my_reviews_$userPhone');
        if (reviewsRaw != null) {
          myReviews = reviewsRaw
              .map((r) =>
                  ReviewModel.fromJson(jsonDecode(r) as Map<String, dynamic>))
              .toList();
        } else {
          myReviews = [];
        }
      }
    } else {
      myReviews = [];
    }

    final prefs = await SharedPreferences.getInstance();

    // Load alerts from Supabase, fall back to local SharedPreferences
    bool loadedFromSupabase = false;
    if (userPhone.isNotEmpty) {
      try {
        final alertsData = await supabase
            .from('alerts')
            .select()
            .eq('user_phone', userPhone)
            .order('created_at', ascending: false);

        if (alertsData != null) {
          final List<dynamic> list = alertsData as List<dynamic>;
          myAlerts = list
              .map((a) => AlertModel.fromJson(a as Map<String, dynamic>))
              .toList();
          loadedFromSupabase = true;
          
          // Sync with local SharedPreferences cache
          final alertsRaw = myAlerts.map((a) => jsonEncode(a.toJson())).toList();
          await prefs.setStringList('my_alerts_$userPhone', alertsRaw);
        }
      } catch (e) {
        debugPrint('❌ Error loading alerts from Supabase: $e');
      }
    }

    if (!loadedFromSupabase) {
      // Load alerts — namespaced by phone so each user sees only their own
      final alertsKey = userPhone.isNotEmpty ? 'my_alerts_$userPhone' : 'my_alerts';
      final alertsRaw = prefs.getStringList(alertsKey);
      if (alertsRaw != null) {
        myAlerts = alertsRaw
            .map(
                (a) => AlertModel.fromJson(jsonDecode(a) as Map<String, dynamic>))
            .toList();
      } else {
        myAlerts = [];
      }
    }

    if (userPhone.isNotEmpty) {
      final welcomeCreatedKey = 'welcome_alert_created_$userPhone';
      final hasWelcome = prefs.getBool(welcomeCreatedKey) ?? false;
      if (!hasWelcome && myAlerts.isEmpty) {
        // Create the default welcome alert
        await addAlert(AlertModel(
          title: 'Welcome to ServiceAI!',
          subtitle: 'Welcome to the platform! We are thrilled to have you here. Use our voice or text input to search and book local home services instantly.',
          time: _getFormattedTime(),
          type: 'info',
          isNew: true,
        ));
        await prefs.setBool(welcomeCreatedKey, true);
      }
    }

    notifyListeners();
  }

  Future<void> saveReview(ReviewModel review, {List<String>? tags}) async {
    myReviews.insert(0, review);
    notifyListeners();

    // Save to user-specific local cache (namespaced by phone)
    if (userPhone.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final reviewsRaw = myReviews.map((r) => jsonEncode(r.toJson())).toList();
      await prefs.setStringList('my_reviews_$userPhone', reviewsRaw);
    }

    // Save to Supabase
    if (userPhone.isNotEmpty) {
      try {
        final booking = currentBooking ??
            (allBookings.isNotEmpty ? allBookings.first : null);
        final providerId = booking?.providerId;

        await supabase.from('reviews').insert({
          'user_phone': userPhone,
          'provider_name': review.providerName,
          'provider_id': providerId,
          'booking_id': booking?.bookingId,
          'service_type': review.serviceType,
          'rating': review.rating,
          'comment': review.comment,
          if (tags != null && tags.isNotEmpty) 'tags': tags,
        });
        debugPrint('✅ Review saved to Supabase for $userPhone');

        // Dynamically calculate and update the provider's average rating in the 'providers' table
        if (providerId != null && providerId.isNotEmpty) {
          final response = await supabase
              .from('reviews')
              .select('rating')
              .eq('provider_id', providerId);
          
          if (response != null && response is List && response.isNotEmpty) {
            double sum = 0;
            for (var item in response) {
              sum += (item['rating'] as num?)?.toDouble() ?? 0.0;
            }
            final newAvg = double.parse((sum / response.length).toStringAsFixed(1));
            
            // Update provider rating in Supabase
            await supabase
                .from('providers')
                .update({'rating': newAvg})
                .eq('id', providerId);
            debugPrint('✅ Updated provider $providerId rating to $newAvg');
          }
        }

        // Refresh bookings so the new ratings are pulled in immediately
        await loadBookings();
      } catch (e) {
        debugPrint('❌ Error saving review and updating provider rating: $e');
      }
    } else {
      debugPrint('⚠️ userPhone is empty — review not saved to Supabase');
    }
  }

  Future<void> addAlert(AlertModel alert) async {
    AlertModel finalAlert = alert;

    if (userPhone.isNotEmpty) {
      try {
        final inserted = await supabase
            .from('alerts')
            .insert({
              'user_phone': userPhone,
              'title': alert.title,
              'subtitle': alert.subtitle,
              'time': alert.time,
              'type': alert.type,
              'is_new': alert.isNew,
            })
            .select()
            .maybeSingle();

        if (inserted != null) {
          finalAlert = AlertModel.fromJson(inserted);
        }
      } catch (e) {
        debugPrint('❌ Error inserting alert to Supabase: $e');
      }
    }

    myAlerts.insert(0, finalAlert);
    notifyListeners();

    if (userPhone.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final alertsRaw = myAlerts.map((a) => jsonEncode(a.toJson())).toList();
      await prefs.setStringList('my_alerts_$userPhone', alertsRaw);
    }
  }

  String _getFormattedTime() {
    final now = DateTime.now();
    final hour =
        now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Future<void> markAllAlertsAsRead() async {
    bool changed = false;
    for (int i = 0; i < myAlerts.length; i++) {
      if (myAlerts[i].isNew) {
        myAlerts[i] = myAlerts[i].copyWith(isNew: false);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      if (userPhone.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final alertsRaw = myAlerts.map((a) => jsonEncode(a.toJson())).toList();
        await prefs.setStringList('my_alerts_$userPhone', alertsRaw);

        // Update in Supabase
        try {
          await supabase
              .from('alerts')
              .update({'is_new': false})
              .eq('user_phone', userPhone);
        } catch (e) {
          debugPrint('❌ Error updating alerts as read in Supabase: $e');
        }
      }
    }
  }

  Future<void> deleteAlert(AlertModel alert) async {
    myAlerts.removeWhere((a) => 
      (alert.id != null && a.id == alert.id) || 
      (alert.id == null && a.title == alert.title && a.time == alert.time)
    );
    notifyListeners();

    if (userPhone.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final alertsRaw = myAlerts.map((a) => jsonEncode(a.toJson())).toList();
      await prefs.setStringList('my_alerts_$userPhone', alertsRaw);

      if (alert.id != null) {
        try {
          await supabase
              .from('alerts')
              .delete()
              .eq('id', alert.id!);
          debugPrint('✅ Alert deleted from Supabase');
        } catch (e) {
          debugPrint('❌ Error deleting alert from Supabase: $e');
        }
      }
    }
  }

  Future<bool> saveUserData({
    required String name,
    required String phone,
    required String location,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    final oldPhone = userPhone;

    // If changing phone number, check if the target phone is already registered to another account
    if (oldPhone.isNotEmpty && oldPhone != phone) {
      try {
        final existingUser = await supabase
            .from('users')
            .select('phone')
            .eq('phone', phone)
            .maybeSingle();
        if (existingUser != null) {
          debugPrint('Cannot update profile: Phone number $phone is already registered.');
          return false;
        }
      } catch (e) {
        debugPrint('Error verifying phone uniqueness: $e');
      }
    }

    await prefs.setString('user_name', name);
    await prefs.setString('user_phone', phone);
    await prefs.setString('user_location', location);
    await prefs.setBool('onboarding_done', true);
    
    userName = name;
    userPhone = phone;
    userLocation = location;

    // Retrieve user bookings, reviews, alerts and set up real-time sync for this phone number
    await loadReviewsAndAlerts();
    await loadBookings();
    _setupRealtime();
    
    notifyListeners();

    // Call Next.js backend to update the profile and write to Google Sheets
    try {
      final success = await ApiService.updateProfile(
        userName: name,
        userPhone: phone,
        oldPhone: oldPhone.isNotEmpty ? oldPhone : phone,
        userLocation: location,
        sessionId: sessionId,
      );
      return success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_done') ?? false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_phone');
    await prefs.remove('user_location');
    await prefs.remove('onboarding_done');
    userName = '';
    userPhone = '';
    userLocation = '';
    allBookings = [];
    myReviews = [];
    myAlerts = [];
    resetSession();
    try {
      await supabase.auth.signOut();
    } catch (_) {}
    notifyListeners();
  }

  // ── Parse request ─────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> parseUserRequest(String text) async {
    isLoading = true;
    error = null;
    generateNewSessionId();
    isResultsAutoBookCancelled = false;
    isConfirmAutoBookCancelled = false;
    notifyListeners();

    try {
      final result = await ApiService.parseRequest(
        text,
        sessionId,
        userLocation: userLocation.isNotEmpty ? userLocation : null,
      );
      final parsed = result['parsedRequest'] as ParsedRequest;
      final sanitizedLoc = _sanitizeLocation(
        parsed.location,
        text,
        userLocation,
      );
      parsedRequest = parsed.copyWith(location: sanitizedLoc);
      final newLogs = result['logs'] as List<AgentLog>;
      agentLogs = [...agentLogs, ...newLogs];
      isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      isLoading = false;
      error = _friendlyError(e.toString());
      notifyListeners();
      return null;
    }
  }

  // ── Fetch providers ───────────────────────────────────────────────────────
  Future<bool> fetchProviders({
    String? overrideService,
    String? overrideLocation,
  }) async {
    if (parsedRequest == null) return false;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final rawLoc = overrideLocation ?? parsedRequest!.location;
      final sanitizedLoc = _sanitizeLocation(
        rawLoc,
        parsedRequest!.rawText,
        userLocation,
      );

      final result = await ApiService.getProviders(
        serviceType: overrideService ?? parsedRequest!.serviceType,
        location: sanitizedLoc,
        date: parsedRequest!.date,
        time: parsedRequest!.time,
        urgency: parsedRequest!.urgency,
        sessionId: sessionId,
      );

      providers = result['providers'] as List<ProviderModel>;
      selectionReasoning = result['selectionReasoning']?.toString();
      final newLogs = result['logs'] as List<AgentLog>;
      agentLogs = [...agentLogs, ...newLogs];

      if (providers.isNotEmpty) {
        selectedProvider = providers.first;
      }

      isLoading = false;
      notifyListeners();
      return providers.isNotEmpty;
    } catch (e) {
      isLoading = false;
      final msg = e.toString();
      if (msg.contains('NO_PROVIDER_FOUND')) {
        providers = [];
        noProviderReason = 'No providers available for this area or time.';
        notifyListeners();
        return false;
      }
      error = _friendlyError(msg);
      notifyListeners();
      return false;
    }
  }

  // ── Confirm booking ───────────────────────────────────────────────────────
  Future<BookingModel?> confirmBooking(
    ProviderModel provider,
    String date,
    String time, {
    bool sendWhatsappMsg = false,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final booking = await ApiService.bookService(
        userName: userName,
        userPhone: userPhone,
        providerId: provider.id,
        serviceType: parsedRequest?.serviceType ?? provider.specialization,
        date: date,
        time: time,
        price: provider.estimatedPrice,
        location: parsedRequest?.location ?? userLocation,
        sessionId: sessionId,
        priceBreakdown: provider.priceBreakdown,
      );

      final bookingWithSession = BookingModel(
        bookingId: booking.bookingId,
        providerName: booking.providerName.isNotEmpty
            ? booking.providerName
            : provider.name,
        providerId:
            booking.providerId.isNotEmpty ? booking.providerId : provider.id,
        serviceType: booking.serviceType.isNotEmpty
            ? booking.serviceType
            : (parsedRequest?.serviceType ?? provider.specialization),
        date: booking.date.isNotEmpty ? booking.date : date,
        time: booking.time.isNotEmpty ? booking.time : time,
        price: booking.price > 0 ? booking.price : provider.estimatedPrice,
        status:
            booking.status.isNotEmpty ? booking.status : 'Provider Notified',
        whatsappSentToUser: booking.whatsappSentToUser,
        whatsappSentToProvider: booking.whatsappSentToProvider,
        priceBreakdown: booking.priceBreakdown.isNotEmpty
            ? booking.priceBreakdown
            : provider.priceBreakdown,
        location: booking.location ?? parsedRequest?.location ?? userLocation,
        createdAt: booking.createdAt,
        sessionId: sessionId,
      );

      currentBooking = bookingWithSession;
      bookingStatus = bookingWithSession.status;
      await saveBooking(bookingWithSession);
      await addAlert(AlertModel(
        title: 'Booking Confirmed!',
        subtitle:
            'Your ${bookingWithSession.serviceType} with ${bookingWithSession.providerName} is scheduled for ${bookingWithSession.date} at ${bookingWithSession.time}.',
        time: _getFormattedTime(),
        type: 'success',
        isNew: true,
      ));

      // Send WhatsApp notifications and capture result
      bool whatsappSentUser = false;
      bool whatsappSentProvider = false;
      if (sendWhatsappMsg) {
        try {
          final sent = await ApiService.sendWhatsappWithResult(bookingData: {
            'customerName': userName,
            'customerPhone': userPhone,
            'providerName': provider.name,
            'providerPhone': provider.phone,
            'service': bookingWithSession.serviceType,
            'date': bookingWithSession.date,
            'time': bookingWithSession.time,
            'location': bookingWithSession.location ?? userLocation,
            'price': bookingWithSession.price,
            'bookingId': bookingWithSession.bookingId,
            'scheduleReminder1HourBefore': true,
            'reminderMessage': 'Your booking for ${bookingWithSession.serviceType} is in 1 hour!',
          });
          whatsappSentUser = sent['customerSent'] as bool? ?? false;
          whatsappSentProvider = sent['providerSent'] as bool? ?? false;
        } catch (_) {
          // WhatsApp failure is non-fatal — booking proceeds
        }
      }

      // Rebuild booking model with updated WhatsApp flags
      final finalBooking = BookingModel(
        bookingId: bookingWithSession.bookingId,
        providerName: bookingWithSession.providerName,
        providerId: bookingWithSession.providerId,
        serviceType: bookingWithSession.serviceType,
        date: bookingWithSession.date,
        time: bookingWithSession.time,
        price: bookingWithSession.price,
        status: bookingWithSession.status,
        whatsappSentToUser: whatsappSentUser,
        whatsappSentToProvider: whatsappSentProvider,
        priceBreakdown: bookingWithSession.priceBreakdown,
        location: bookingWithSession.location,
        createdAt: bookingWithSession.createdAt,
        sessionId: bookingWithSession.sessionId,
      );

      currentBooking = finalBooking;
      // Update in allBookings list
      if (allBookings.isNotEmpty &&
          allBookings.first.bookingId == finalBooking.bookingId) {
        allBookings[0] = finalBooking;
      }
      await saveAllBookingsLocally();

      // Auto-advance to "Provider Notified" since WhatsApp was dispatched
      bookingStatus = 'Provider Notified';
      await addAlert(AlertModel(
        title: 'Provider Notified',
        subtitle:
            '${finalBooking.providerName} has been notified about your ${finalBooking.serviceType} booking.',
        time: _getFormattedTime(),
        type: 'info',
        isNew: true,
      ));

      isLoading = false;
      notifyListeners();
      return finalBooking;
    } catch (e) {
      isLoading = false;
      error = _friendlyError(e.toString());
      notifyListeners();
      return null;
    }
  }

  // ── Fetch agent logs ──────────────────────────────────────────────────────
  Future<void> fetchAgentLogs({String? overrideSessionId}) async {
    isLoading = true;
    notifyListeners();
    final sessId = overrideSessionId ?? sessionId;
    try {
      if (sessId.startsWith('S_MOCK_')) {
        agentLogs = _getMockLogsForSession(sessId);
        selectionReasoning = _getMockReasoningForSession(sessId);
      } else {
        final logs = await ApiService.getLogs(sessId);
        if (logs.isNotEmpty) {
          agentLogs = logs;
          if (sessId != sessionId) {
            selectionReasoning =
                "Provider successfully matched based on historical parameters.";
          }
        }
      }
    } catch (_) {}
    isLoading = false;
    notifyListeners();
  }

  // ── Booking status stepper simulation ────────────────────────────────────
  void simulateNextStatus() {
    final idx = statusSteps.indexOf(bookingStatus);
    if (idx < statusSteps.length - 1) {
      bookingStatus = statusSteps[idx + 1];
      if (currentBooking != null) {
        currentBooking!.status = bookingStatus;

        // Also update in allBookings list
        for (var b in allBookings) {
          if (b.bookingId == currentBooking!.bookingId) {
            b.status = bookingStatus;
          }
        }

        saveAllBookingsLocally();

        // Update in Google Sheets
        ApiService.updateBookingStatus(
          bookingId: currentBooking!.bookingId,
          status: bookingStatus,
        );

        // Dynamic real-time alerts
        if (bookingStatus == 'Service Started') {
          addAlert(AlertModel(
            title: 'Service Started',
            subtitle:
                '${currentBooking!.providerName} has started the ${currentBooking!.serviceType} service.',
            time: _getFormattedTime(),
            type: 'info',
            isNew: true,
          ));
        } else if (bookingStatus == 'Completed') {
          addAlert(AlertModel(
            title: 'Service Completed!',
            subtitle:
                'Hope you liked the work by ${currentBooking!.providerName}. Please rate your experience.',
            time: _getFormattedTime(),
            type: 'success',
            isNew: true,
          ));
        }
      }
      notifyListeners();
    }
  }

  Future<bool> updateBookingStatus(String bookingId, String newStatus) async {
    // Update locally
    for (var b in allBookings) {
      if (b.bookingId == bookingId) {
        b.status = newStatus;
      }
    }
    if (currentBooking?.bookingId == bookingId) {
      currentBooking!.status = newStatus;
      bookingStatus = newStatus;
    }

    if (newStatus == 'Cancelled') {
      BookingModel? cancelledBooking;
      for (var b in allBookings) {
        if (b.bookingId == bookingId) {
          cancelledBooking = b;
          break;
        }
      }
      if (cancelledBooking != null) {
        await addAlert(AlertModel(
          title: 'Booking Cancelled',
          subtitle:
              'Your ${cancelledBooking.serviceType} booking with ${cancelledBooking.providerName} has been cancelled.',
          time: _getFormattedTime(),
          type: 'warning',
          isNew: true,
        ));
      }
    }

    await saveAllBookingsLocally();
    notifyListeners();

    try {
      final success = await ApiService.updateBookingStatus(
        bookingId: bookingId,
        status: newStatus,
      );
      return success;
    } catch (_) {
      return false;
    }
  }

  bool get isBookingComplete => bookingStatus == 'Completed';

  // ── Session management ────────────────────────────────────────────────────
  void generateNewSessionId() {
    sessionId = 'S${DateTime.now().millisecondsSinceEpoch}';
  }

  void resetSession() {
    parsedRequest = null;
    providers = [];
    selectedProvider = null;
    currentBooking = null;
    agentLogs = [];
    selectionReasoning = null;
    noProviderReason = null;
    bookingStatus = 'Confirmed';
    error = null;
    isLoading = false;
    voiceText = '';
    generateNewSessionId();
    notifyListeners();
  }

  /// Sets a specific booking as the active tracked booking (used from Bookings tab → Track button).
  void setCurrentBookingForTracking(BookingModel booking) {
    currentBooking = booking;
    // Sync bookingStatus stepper to the booking's actual status
    if (statusSteps.contains(booking.status)) {
      bookingStatus = booking.status;
    } else {
      bookingStatus = 'Confirmed';
    }
    notifyListeners();
  }

  // ── Voice state ───────────────────────────────────────────────────────────
  void setListening(bool value) {
    isListening = value;
    notifyListeners();
  }

  void setVoiceText(String text) {
    voiceText = text;
    notifyListeners();
  }

  // ── Helper ────────────────────────────────────────────────────────────────
  String _friendlyError(String raw) {
    if (raw.contains('SocketException') ||
        raw.contains('Connection refused') ||
        raw.contains('NetworkException')) {
      return 'Internet Error: $raw';
    }
    if (raw.contains('TimeoutException')) {
      return 'Request timed out — the server is taking too long. Please try again.';
    }
    if (raw.contains('MISSING_FIELDS')) {
      return 'Booking failed: missing required details. Please try again.';
    }
    if (raw.contains('SHEETS_ERROR')) {
      return 'Server database error — please try again in a moment.';
    }
    // Strip noisy prefixes before showing to user
    final cleaned = raw
        .replaceAll('Exception: Booking Error: Exception: ', '')
        .replaceAll('Exception: Booking Error: ', '')
        .replaceAll('Exception: Backend Parser Error: Exception: ', '')
        .replaceAll('Exception: Backend Parser Error: ', '')
        .replaceAll('Exception: ', '');
    return 'Something went wrong: $cleaned';
  }

  // Mock logs helper generators
  List<AgentLog> _getMockLogsForSession(String sessId) {
    if (sessId == 'S_MOCK_AC_1') {
      return [
        AgentLog(
          agent: 'User Intent Parser',
          action: "Analyzing request: 'AC repair in G-13 tomorrow morning'",
          decision:
              "Extracted Service: AC Repair, Location: G-13, Date: 12 May 2026, Time: 10:00 AM",
          reasoning:
              "The request specifies 'AC' which maps to 'AC Repair' and 'tomorrow morning' which translates to 12 May 2026 10:00 AM.",
          timestamp: DateTime.now().toIso8601String(),
          timeTakenMs: 320,
        ),
        AgentLog(
          agent: 'Provider Discovery Agent',
          action: "Searching for providers specialized in AC Repair near G-13",
          decision:
              "Found 3 providers: Ali AC Services, Malik AC Master, Khan Technicians",
          reasoning:
              "Filtered active providers based on specialization 'AC Repair' and location coverage for 'G-13'. Checked working hours matching 10:00 AM slot.",
          timestamp: DateTime.now().toIso8601String(),
          timeTakenMs: 450,
        ),
        AgentLog(
          agent: 'Scoring & Ranking Agent',
          action: "Evaluating provider ratings, distance, and price",
          decision: "Ranked Ali AC Services #1 (Score: 94/100)",
          reasoning:
              "Ali AC Services has the highest score of 94/100, having an outstanding 4.8 rating, 1.2km distance, and competitive pricing of PKR 2500, whereas Malik AC Master is 4.5km away and Khan Technicians is more expensive.",
          timestamp: DateTime.now().toIso8601String(),
          timeTakenMs: 610,
        ),
      ];
    } else {
      return [
        AgentLog(
          agent: 'User Intent Parser',
          action:
              "Analyzing request: 'plumber needed urgently for leaking pipe'",
          decision:
              "Extracted Service: Plumber, Location: F-11, Date: 5 April 2026, Time: 02:30 PM",
          reasoning:
              "The request mentions 'plumber' and 'leaking pipe' which maps to 'Plumber' specialization.",
          timestamp: DateTime.now().toIso8601String(),
          timeTakenMs: 280,
        ),
        AgentLog(
          agent: 'Provider Discovery Agent',
          action: "Searching for plumbers near F-11",
          decision: "Found 2 active plumbers: Imran Plumber, Jamil Plumbing",
          reasoning:
              "Filtered based on location coverage and current availability for instant dispatch.",
          timestamp: DateTime.now().toIso8601String(),
          timeTakenMs: 390,
        ),
        AgentLog(
          agent: 'Scoring & Ranking Agent',
          action: "Evaluating ratings and travel time for urgent dispatch",
          decision: "Ranked Imran Plumber #1 (Score: 88/100)",
          reasoning:
              "Imran Plumber is located closer (0.8km) with a travel time of only 5 mins, making him the optimal choice for an urgent leakage service.",
          timestamp: DateTime.now().toIso8601String(),
          timeTakenMs: 510,
        ),
      ];
    }
  }

  String _sanitizeLocation(String loc, String text, String userLoc) {
    final cleanLoc = loc.trim();
    if (cleanLoc.isEmpty) return userLoc.isNotEmpty ? userLoc : 'Islamabad';

    final lowerLoc = cleanLoc.toLowerCase();
    final cities = [
      'islamabad',
      'rawalpindi',
      'lahore',
      'karachi',
      'faisalabad',
      'multan'
    ];

    for (final city in cities) {
      if (lowerLoc.contains(city)) {
        return cleanLoc;
      }
    }

    final lowerText = text.toLowerCase();
    for (final city in cities) {
      if (lowerText.contains(city)) {
        final capitalizedCity = city[0].toUpperCase() + city.substring(1);
        return '$cleanLoc, $capitalizedCity';
      }
    }

    final lowerUserLoc = userLoc.toLowerCase();
    for (final city in cities) {
      if (lowerUserLoc.contains(city)) {
        final capitalizedCity = city[0].toUpperCase() + city.substring(1);
        return '$cleanLoc, $capitalizedCity';
      }
    }

    return '$cleanLoc, Islamabad';
  }

  String _getMockReasoningForSession(String sessId) {
    if (sessId == 'S_MOCK_AC_1') {
      return "Ali AC Services was selected because they are highly rated (4.8 stars), situated only 1.2km from G-13, and their estimated price of PKR 2500 is very reasonable. Furthermore, their availability aligned perfectly with your requested slot (tomorrow 10:00 AM).";
    } else {
      return "Imran Plumber was chosen because of his extremely close proximity (0.8km) to F-11, enabling a response time of under 10 minutes. This matches the urgent nature of your leaking pipe request perfectly.";
    }
  }
}

