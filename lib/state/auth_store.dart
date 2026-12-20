import 'package:material_ui/material_ui.dart';

import '../data/auth_api.dart';

/// Holds the token for the session. In a real app this is where a secure
/// storage read would go; the screens do not care either way.
class AuthStore extends ChangeNotifier {
  AuthStore({required this.api});

  final AuthApi api;

  String? _token;
  bool _busy = false;
  String? _error;

  String? get token => _token;
  bool get isSignedIn => _token != null;
  bool get busy => _busy;
  String? get error => _error;

  Future<bool> signIn({required String email, required String password}) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final session = await api.signIn(email: email, password: password);
      _token = session.token;
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'تعذّر الاتصال بالخادم';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void signOut() {
    if (_token == null) return;
    _token = null;
    _error = null;
    notifyListeners();
  }
}
