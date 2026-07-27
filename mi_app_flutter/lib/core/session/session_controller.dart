import '../../services/token_storage_service.dart';

class SessionController {
  SessionController._();

  static final instance = SessionController._();

  String? _token;

  String? get token => _token;

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  // =========================
  // 🚀 INIT (SYNC WITH STORAGE)
  // =========================
  Future<void> init() async {
    await TokenStorage.init(); // asegura cache caliente
    _token = TokenStorage.getAccessTokenSyncSafe();
  }

  // =========================
  // 🔐 SET TOKEN
  // =========================
  void setToken(String token) {
    _token = token;
  }

  // =========================
  // 🧹 CLEAR SESSION (LOGOUT)
  // =========================
  Future<void> clear() async {
    _token = null;
    await TokenStorage.clear();
  }

  // =========================
  // 🔄 SYNC FROM STORAGE (OPTIONAL SAFE REFRESH)
  // =========================
  Future<void> reload() async {
    _token = await TokenStorage.getAccessToken();
  }
}
