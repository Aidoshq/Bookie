import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  final SecureStore store;
  bool signedIn, busy = false;
  String? error;
  AuthModel(this.store, String? token) : signedIn = token != null;
  Future<void> login(String email, String password) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (email.toLowerCase() == 'error@example.com') {
        error = 'Demo server rejected sign-in.';
        return;
      }
      await store.writeToken('bookie-demo-session');
      signedIn = true;
    } on Exception {
      error = 'Could not save session. Please retry.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await store.clear();
    signedIn = false;
    notifyListeners();
  }
}
