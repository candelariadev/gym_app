import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

class FirebaseGoogleIdentityProvider implements ExternalIdentityProvider {
  FirebaseGoogleIdentityProvider.deferred({
    required Future<void> Function() initializeFirebase,
    FirebaseAuth? firebaseAuth,
  }) : _initializeFirebase = initializeFirebase,
       _providedAuth = firebaseAuth;

  static Future<FirebaseGoogleIdentityProvider> initialize({
    FirebaseOptions? options,
    FirebaseAuth? firebaseAuth,
  }) async {
    final provider = FirebaseGoogleIdentityProvider.deferred(
      initializeFirebase: () async {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(options: options);
        }
      },
      firebaseAuth: firebaseAuth,
    );
    await provider._prepareGoogle();
    return provider;
  }

  final Future<void> Function() _initializeFirebase;
  final FirebaseAuth? _providedAuth;
  FirebaseAuth get _firebaseAuth => _providedAuth ?? FirebaseAuth.instance;
  Future<void>? _googleInitialization;

  Future<void> _prepareGoogle() async {
    await _initializeFirebase();
    final pending = _googleInitialization ??= GoogleSignIn.instance
        .initialize();
    try {
      await pending;
    } catch (_) {
      if (identical(_googleInitialization, pending)) {
        _googleInitialization = null;
      }
      rethrow;
    }
  }

  String? emailForUser(String firebaseUid) {
    final user = _firebaseAuth.currentUser;
    return user?.uid == firebaseUid ? user?.email : null;
  }

  @override
  Future<String> signInWithGoogle() async {
    await _prepareGoogle();
    final googleUser = await GoogleSignIn.instance.authenticate();
    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google did not return an ID token');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _firebaseAuth.signInWithCredential(credential);
    final firebaseToken = await result.user?.getIdToken(true);
    if (firebaseToken == null || firebaseToken.isEmpty) {
      throw StateError('Firebase did not return an ID token');
    }
    return firebaseToken;
  }

  @override
  Future<String> refreshIdToken() async {
    await _initializeFirebase();
    final token = await _firebaseAuth.currentUser?.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw StateError('Firebase session is missing');
    }
    return token;
  }

  @override
  Future<void> signOut() async {
    await _initializeFirebase();
    await Future.wait([
      _firebaseAuth.signOut(),
      _prepareGoogle().then((_) => GoogleSignIn.instance.signOut()),
    ]);
  }
}
