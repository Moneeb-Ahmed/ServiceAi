/// Central API configuration for ServiceAI.
/// All calls now go directly to Supabase Edge Functions — no Vercel/local backend needed.
class ApiConfig {
  static const String supabaseUrl = 'https://fnrifrjfzglomuvhgqok.supabase.co';
  static const String functionsBase = '$supabaseUrl/functions/v1';

  // ── Edge Function URLs ──────────────────────────────────────────────────────
  static const String parseRequest = '$functionsBase/parse-request';
  static const String getProviders = '$functionsBase/get-providers';
  static const String bookService = '$functionsBase/book-service';
  static const String sendWhatsapp = '$functionsBase/send-whatsapp';
  static const String updateBooking = '$functionsBase/update-booking';
  static const String updateProfile = '$functionsBase/update-profile';
  static const String reportIssue = '$functionsBase/report-issue';

  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
  };
}
