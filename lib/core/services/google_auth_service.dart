import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class GoogleAuthService {
  late GoogleSignIn _googleSignIn;
  
  GoogleAuthService() {
    _googleSignIn = GoogleSignIn(
      scopes: [
        'email',
        'profile',
        'openid',
      ],
      // For web, client ID comes from meta tag in index.html
    );
  }

  // Sign in silently (for web, shows One Tap if available)
  Future<GoogleSignInAccount?> signInSilently() async {
    try {
      return await _googleSignIn.signInSilently();
    } catch (e) {
      debugPrint('Silent sign-in failed: $e');
      return null;
    }
  }

  // Manual sign in (opens popup on web)
  Future<GoogleSignInAccount?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      return account;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
  }

  // Get ID Token
  Future<String?> getIdToken() async {
    try {
      final user = _googleSignIn.currentUser;
      if (user == null) return null;
      
      final auth = await user.authentication;
      return auth.idToken;
    } catch (e) {
      debugPrint('Get token error: $e');
      return null;
    }
  }

  // Get Access Token
  Future<String?> getAccessToken() async {
    try {
      final user = _googleSignIn.currentUser;
      if (user == null) return null;
      
      final auth = await user.authentication;
      return auth.accessToken;
    } catch (e) {
      debugPrint('Get access token error: $e');
      return null;
    }
  }

  // Check if signed in
  bool get isSignedIn => _googleSignIn.currentUser != null;
  
  // Current user
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
  
  // Get GoogleSignIn instance (for renderButton)
  GoogleSignIn get googleSignIn => _googleSignIn;
}
