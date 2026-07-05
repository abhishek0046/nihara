/// White-label configuration for the Nihara platform.
/// Modify this single file to rebrand the entire application.
class AppConfig {
  AppConfig._();

  // ── Brand ──────────────────────────────────────────────
  static const String brandName = 'NIHARAZZZ';
  static const String tagline = "Women's Fashion — Reimagined";
  static const String logoAssetPath = 'assets/images/logo.png';

  // ── Supabase ───────────────────────────────────────────
  static const String supabaseUrl = 'https://zomswusmchhkwxntqgcd.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpvbXN3dXNtY2hoa3d4bnRxZ2NkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgzODU3NjYsImV4cCI6MjA5Mzk2MTc2Nn0.TOd6piPPn4TkNb29wWHDDyscVkJYpDFExv08-Jic8Tk';

  // ── Razorpay ───────────────────────────────────────────
  static const String razorpayKeyId =
      'rzp_test_XXXXXXXXXXXXXX'; // Replace with real key

  // ── Contact ────────────────────────────────────────────
  static const String contactEmail = 'hello@nihara.in';
  static const String supportPhone = '+91 98765 43210';

  // ── Social Links ───────────────────────────────────────
  static const String instagramUrl = 'https://instagram.com/nihara';
  static const String facebookUrl = 'https://facebook.com/nihara';
  static const String whatsappUrl = 'https://wa.me/919876543210';

  // ── Delivery ───────────────────────────────────────────
  static const double freeDeliveryThreshold = 999.0;
  static const double standardDeliveryFee = 79.0;

  // ── Feature Flags ──────────────────────────────────────
  static const bool enableReviews = true;
  static const bool enablePromoCodes = true;
  static const bool enableWishlist = true;
  static const bool enableRazorpay = true;

  // ── Inventory ──────────────────────────────────────────
  static const int lowStockThreshold = 5;
  static const int maxBanners = 8;
}
