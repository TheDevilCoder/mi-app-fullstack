import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _accessTokenKey = "access_token";
  static const _refreshTokenKey = "refresh_token";

  // =========================
  // 🧠 MEMORY CACHE (FAST PATH)
  // =========================
  static String? _accessTokenCache;
  static String? _refreshTokenCache;

  // =========================
  // 🚀 INIT (MUST CALL ON APP START)
  // =========================
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    _accessTokenCache = prefs.getString(_accessTokenKey);
    _refreshTokenCache = prefs.getString(_refreshTokenKey);
  }

  // =========================
  // 💾 SAVE TOKENS
  // =========================
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    _accessTokenCache = accessToken;
    _refreshTokenCache = refreshToken;

    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  // =========================
  // 🔐 GET TOKENS (ASYNC SAFE)
  // =========================
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString(_accessTokenKey);

    _accessTokenCache = token;

    return token;
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString(_refreshTokenKey);
    _refreshTokenCache = token;

    return token;
  }

  // =========================
  // ⚡ SYNC ACCESS (FOR ROUTER ONLY)
  // =========================
  static String? getAccessTokenSyncSafe() {
    return _accessTokenCache;
  }

  static String? getRefreshTokenSyncSafe() {
    return _refreshTokenCache;
  }

  // =========================
  // 🧹 CLEAR / LOGOUT
  // =========================
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    _accessTokenCache = null;
    _refreshTokenCache = null;

    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  // =========================
  // 🔍 DEBUG HELPER (OPTIONAL)
  // =========================
  static Future<void> debugPrintTokens() async {
    final prefs = await SharedPreferences.getInstance();

    final access = prefs.getString(_accessTokenKey);
    final refresh = prefs.getString(_refreshTokenKey);

    // ignore: avoid_print
    print("🔐 ACCESS TOKEN: $access");
    // ignore: avoid_print
    print("🔐 REFRESH TOKEN: $refresh");
  }
}
