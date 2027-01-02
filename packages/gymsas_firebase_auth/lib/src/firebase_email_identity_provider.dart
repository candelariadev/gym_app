import 'package:firebase_auth/firebase_auth.dart';
import 'package:gymsas_auth/gymsas_auth.dart';

class FirebaseEmailIdentityProvider implements EmailPasswordIdentityProvider {
  FirebaseEmailIdentityProvider({
    required AccountEmailSender emails,
    FirebaseAuth? auth,
    Future<void> Function()? initialize,
  }) : _emails = emails,
       _providedAuth = auth,
       _initialize = initialize;

  final AccountEmailSender _emails;
  final FirebaseAuth? _providedAuth;
  final Future<void> Function()? _initialize;

  FirebaseAuth get _auth => _providedAuth ?? FirebaseAuth.instance;

  @override
  Future<String> authenticate({
    required String email,
    required String password,
    required bool createAccount,
  }) => _run(() async {
    if (createAccount) await _emails.checkAddress(email);
    final credential = createAccount
        ? await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          )
        : await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
    final user = credential.user;
    if (user == null) throw const AuthException(AuthErrorCode.invalidSession);

    if (createAccount && !user.emailVerified) await _sendVerification(user);
    return _verifiedToken();
  });

  Future<User> _signInForVerification(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) throw const AuthException(AuthErrorCode.invalidSession);
    return user;
  }

  @override
  Future<void> resendVerification(String email, String password) =>
      _run(() async {
        final user = await _signInForVerification(email, password);
        if (!user.emailVerified) await _sendVerification(user);
      });

  Future<void> _sendVerification(User user) async {
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw const AuthException(AuthErrorCode.invalidSession);
    }
    await _emails.sendVerification(token);
  }

  @override
  Future<void> resetPassword(String email) => _emails.sendPasswordReset(email);

  @override
  Future<void> deleteUnverifiedAccount(String email, String password) =>
      _run(() async {
        final user = await _signInForVerification(email, password);
        if (user.emailVerified ||
            user.providerData.any((entry) => entry.providerId != 'password')) {
          throw const AuthException(AuthErrorCode.invalidSession);
        }
        await user.delete();
      });

  @override
  Future<String> refreshIdToken() => _run(_verifiedToken);

  Future<String> _verifiedToken() async {
    final current = _auth.currentUser;
    if (current == null) {
      throw const AuthException(AuthErrorCode.invalidSession);
    }
    await current.reload();
    final user = _auth.currentUser;
    if (user == null || user.uid != current.uid) {
      throw const AuthException(AuthErrorCode.invalidSession);
    }
    if (!user.emailVerified) {
      throw const AuthException(AuthErrorCode.emailVerificationRequired);
    }
    final token = await user.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw const AuthException(AuthErrorCode.invalidSession);
    }
    return token;
  }

  @override
  Future<void> signOut() => _run(() => _auth.signOut());

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      await _initialize?.call();
      return await action();
    } on FirebaseAuthException catch (error) {
      throw AuthException(switch (error.code) {
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' ||
        'invalid-email' ||
        'user-disabled' => AuthErrorCode.invalidCredentials,
        'email-already-in-use' => AuthErrorCode.emailAlreadyInUse,
        'weak-password' ||
        'password-does-not-meet-requirements' => AuthErrorCode.weakPassword,
        'operation-not-allowed' ||
        'too-many-requests' => AuthErrorCode.authUnavailable,
        'network-request-failed' => AuthErrorCode.network,
        'requires-recent-login' => AuthErrorCode.invalidSession,
        _ => AuthErrorCode.unexpected,
      });
    }
  }
}
