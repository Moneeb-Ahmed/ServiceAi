import 'dart:developer' as dev;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/parsed_request.dart';
import '../models/provider_model.dart';
import '../models/booking_model.dart';
import '../models/agent_log.dart';
import '../main.dart'; // To access the global 'supabase' client

class ApiService {
  // ── 1. Parse user request ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>> parseRequest(
    String text,
    String sessionId, {
    String? userLocation,
  }) async {
    try {
      final res = await supabase.functions.invoke(
        'parse-request',
        body: {
          'text': text,
          'sessionId': sessionId,
          if (userLocation != null) 'userLocation': userLocation,
        },
      );

      final data = res.data as Map<String, dynamic>;

      if (data['success'] == true) {
        final requestData = data['data'] as Map<String, dynamic>;
        List<AgentLog> logs = [];
        if (data['logs'] is List) {
          logs = (data['logs'] as List)
              .map((l) => AgentLog.fromJson(l as Map<String, dynamic>))
              .toList();
        }

        return {
          'parsedRequest': ParsedRequest.fromJson(requestData),
          'logs': logs,
          'confirmationNeeded': requestData['confirmationNeeded'] ?? false,
          'confirmationQuestion': requestData['confirmationQuestion'],
        };
      }

      throw Exception(data['message'] ?? 'Failed to parse request');
    } catch (e, st) {
      dev.log('❌ [ApiService] parseRequest failed: $e',
          error: e, stackTrace: st);
      rethrow;
    }
  }

  // ── 2. Get ranked providers ────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getProviders({
    required String serviceType,
    required String location,
    String? date,
    String? time,
    String urgency = 'normal',
    required String sessionId,
  }) async {
    try {
      // Determine client coordinates based on city lookup map (defaulting to Islamabad)
      double userLat = 33.6844;
      double userLng = 73.0479;
      final locLower = location.toLowerCase();
      if (locLower.contains('lahore')) {
        userLat = 31.5204;
        userLng = 74.3587;
      } else if (locLower.contains('karachi')) {
        userLat = 24.8607;
        userLng = 67.0011;
      } else if (locLower.contains('rawalpindi')) {
        userLat = 33.5973;
        userLng = 73.0479;
      } else if (locLower.contains('faisalabad')) {
        userLat = 31.4504;
        userLng = 73.1350;
      } else if (locLower.contains('multan')) {
        userLat = 30.1575;
        userLng = 71.5249;
      }

      final res = await supabase.functions.invoke(
        'get-providers',
        body: {
          'serviceType': serviceType,
          'location': location,
          'date': date,
          'time': time,
          'urgency': urgency,
          'sessionId': sessionId,
          'userLat': userLat,
          'userLng': userLng,
        },
      );

      final data = res.data as Map<String, dynamic>;

      if (data['success'] == true) {
        final dataBody = data['data'] as Map<String, dynamic>? ?? {};
        List<ProviderModel> providers = [];
        if (dataBody['providers'] is List) {
          providers = (dataBody['providers'] as List)
              .map((p) => ProviderModel.fromJson(p as Map<String, dynamic>))
              .toList();
        }
        List<AgentLog> logs = [];
        if (data['logs'] is List) {
          logs = (data['logs'] as List)
              .map((l) => AgentLog.fromJson(l as Map<String, dynamic>))
              .toList();
        }
        return {
          'providers': providers,
          'autoSelected': dataBody['autoSelected'],
          'selectionReasoning': dataBody['selectionReasoning'],
          'totalFound': dataBody['totalFound'],
          'logs': logs,
        };
      }
      if (data['error']?.toString() == 'NO_PROVIDER_FOUND') {
        throw Exception('NO_PROVIDER_FOUND');
      }
      throw Exception(data['message']?.toString() ?? 'No providers found');
    } catch (e, st) {
      dev.log('❌ [ApiService] getProviders failed: $e',
          error: e, stackTrace: st);
      rethrow;
    }
  }

  // ── 3. Confirm booking ─────────────────────────────────────────────────────
  static Future<BookingModel> bookService({
    required String userName,
    required String userPhone,
    required String providerId,
    required String serviceType,
    required String date,
    required String time,
    required int price,
    required String location,
    required String sessionId,
    required Map<String, dynamic> priceBreakdown,
  }) async {
    try {
      final res = await supabase.functions.invoke(
        'book-service',
        body: {
          'userName': userName,
          'userPhone': userPhone,
          'providerId': providerId,
          'serviceType': serviceType,
          'date': date,
          'time': time,
          'price': price,
          'location': location,
          'sessionId': sessionId,
          'priceBreakdown': priceBreakdown,
        },
      );

      final data = res.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return BookingModel.fromJson(
          data['data'] as Map<String, dynamic>? ?? {},
        );
      }
      throw Exception(data['message']?.toString() ?? 'Booking failed');
    } catch (e, st) {
      dev.log('❌ [ApiService] bookService failed: $e',
          error: e, stackTrace: st);
      rethrow;
    }
  }

  // ── 4. Get agent logs ──────────────────────────────────────────────────────
  static Future<List<AgentLog>> getLogs(String sessionId) async {
    try {
      final data = await supabase
          .from('agent_logs')
          .select()
          .eq('session_id', sessionId)
          .order('created_at', ascending: true);

      if (data.isNotEmpty) {
        return data
            .map((l) => AgentLog.fromJson(l as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      dev.log('❌ [ApiService] getLogs failed: $e');
      return [];
    }
  }

  // ── 5. Send reminder (No separate function now, just use send-whatsapp) ────
  static Future<bool> sendReminder({
    required String bookingId,
    required String userName,
    required String userPhone,
    required String providerName,
    required String date,
    required String time,
    required int price,
    required String serviceType,
  }) async {
    try {
      final res = await supabase.functions.invoke(
        'send-whatsapp',
        body: {
          'bookingData': {
            'bookingId': bookingId,
            'userName': userName,
            'userPhone': userPhone,
            'providerName': providerName,
            'date': date,
            'time': time,
            'price': price,
            'serviceType': serviceType,
          }
        },
      );

      final data = res.data as Map<String, dynamic>;
      return data['success'] == true;
    } catch (_) {
      return false;
    }
  }

  // ── 6. Update user profile ─────────────────────────────────────────────────
  static Future<bool> updateProfile({
    required String userName,
    required String userPhone,
    required String oldPhone,
    required String userLocation,
    required String sessionId,
  }) async {
    try {
      if (oldPhone.isNotEmpty && oldPhone != userPhone) {
        // If phone changed, update the existing record
        final existing = await supabase
            .from('users')
            .select()
            .eq('phone', oldPhone)
            .maybeSingle();
            
        if (existing != null) {
          await supabase.from('users').update({
            'name': userName,
            'phone': userPhone,
            'location': userLocation,
            'session_id': sessionId,
            'updated_at': DateTime.now().toIso8601String(),
          }).eq('phone', oldPhone);
          return true;
        }
      }

      // If phone didn't change, or no old record found, just upsert
      await supabase.from('users').upsert(
        {
          'name': userName,
          'phone': userPhone,
          'location': userLocation,
          'session_id': sessionId,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'phone',
      );
      return true;
    } catch (e) {
      dev.log('❌ [ApiService] updateProfile failed: $e');
      return false;
    }
  }

  // ── 7. Update booking status ───────────────────────────────────────────────
  static Future<bool> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    try {
      // Direct database update since we have the Supabase SDK now
      await supabase
          .from('bookings')
          .update({'status': status}).eq('booking_id', bookingId);
      return true;
    } catch (e) {
      dev.log('❌ [ApiService] updateBookingStatus failed: $e');
      return false;
    }
  }

  // ── 8. Send WhatsApp Messages ──────────────────────────────────────────────
  static Future<bool> sendWhatsapp({
    required Map<String, dynamic> bookingData,
  }) async {
    try {
      final result = await sendWhatsappWithResult(bookingData: bookingData);
      return result['customerSent'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Returns a map with keys: customerSent (bool), providerSent (bool)
  static Future<Map<String, dynamic>> sendWhatsappWithResult({
    required Map<String, dynamic> bookingData,
  }) async {
    try {
      final res = await supabase.functions.invoke(
        'send-whatsapp',
        body: {
          'bookingData': bookingData,
        },
      );

      final data = res.data as Map<String, dynamic>;
      dev.log(
          'ℹ️ [ApiService] sendWhatsapp response: ${res.status} body: $data');

      if (data['success'] == true) {
        final d = data['data'] as Map<String, dynamic>? ?? {};
        return {
          'customerSent': d['customerSent'] as bool? ?? false,
          'providerSent': d['providerSent'] as bool? ?? false,
        };
      }
      return {'customerSent': false, 'providerSent': false};
    } catch (e, st) {
      dev.log('❌ [ApiService] sendWhatsappWithResult failed: $e',
          error: e, stackTrace: st);
      return {'customerSent': false, 'providerSent': false};
    }
  }
}
