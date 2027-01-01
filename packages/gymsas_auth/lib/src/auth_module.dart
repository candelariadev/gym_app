import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';

import 'application/login_use_case.dart';
import 'application/logout_use_case.dart';
import 'application/refresh_session_use_case.dart';
import 'application/sign_in_with_google_use_case.dart';
import 'application/sign_in_with_email_use_case.dart';
import 'application/complete_individual_onboarding_use_case.dart';
import 'domain/ports/external_identity_provider.dart';
import 'domain/ports/session_repository.dart';
import 'infrastructure/datasources/auth_graphql_data_source.dart';
import 'infrastructure/datasources/federated_auth_graphql_data_source.dart';
import 'infrastructure/mappers/auth_api_error_mapper.dart';
import 'infrastructure/mappers/jwt_claims_mapper.dart';
import 'infrastructure/repositories/auth_repository_impl.dart';
import 'infrastructure/repositories/federated_auth_repository_impl.dart';
import 'infrastructure/repositories/secure_session_repository.dart';
import 'infrastructure/repositories/pending_session_revocations.dart';

class AuthModule {
  AuthModule._({
    required this.loginUseCase,
    required this.completeRequiredPasswordChange,
    required this.changeMyPassword,
    required this.requestAccountDeletion,
    required this.logoutUseCase,
    required this.retryPendingLogouts,
    required this.refreshSessionUseCase,
    required this.sessionRepository,
    this.signInWithGoogleUseCase,
    this.signInWithEmailUseCase,
    this.completeIndividualOnboardingUseCase,
    required GraphQlClient graphQlClient,
  }) : _graphQlClient = graphQlClient;

  factory AuthModule.production({
    required String graphQlEndpoint,
    ExternalIdentityProvider? externalIdentityProvider,
    EmailPasswordIdentityProvider? emailIdentityProvider,
    Future<String> Function()? logoutInstallationId,
    ApiTrace trace = const DeveloperApiTrace(),
  }) {
    final graphQlClient = HttpGraphQlClient(
      endpoint: graphQlEndpoint,
      trace: trace,
    );
    const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    // A 30-day session must not travel to another phone through a backup.
    const sessionRepository = SecureSessionRepository(
      FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.unlocked_this_device,
        ),
      ),
    );
    final revocations = PendingSessionRevocations(
      storage,
      graphQlClient,
      graphQlEndpoint,
      installationId: logoutInstallationId,
    );
    final dataSource = AuthGraphQlDataSource(graphQlClient);
    final authRepository = AuthRepositoryImpl(
      dataSource: dataSource,
      claimsMapper: const JwtClaimsMapper(),
      errorMapper: const AuthApiErrorMapper(),
    );
    final federatedRepository = FederatedAuthRepositoryImpl(
      FederatedAuthGraphQlDataSource(graphQlClient),
      const JwtClaimsMapper(),
      const AuthApiErrorMapper(),
    );

    final ExternalIdentitySession? firebaseSession =
        emailIdentityProvider ?? externalIdentityProvider;

    return AuthModule._(
      loginUseCase: LoginUseCase(
        authRepository: authRepository,
        sessionRepository: sessionRepository,
      ),
      completeRequiredPasswordChange:
          authRepository.completeRequiredPasswordChange,
      changeMyPassword: authRepository.changeMyPassword,
      requestAccountDeletion: dataSource.requestAccountDeletion,
      logoutUseCase: LogoutUseCase(
        sessionRepository,
        firebaseSession,
        revocations.revoke,
      ),
      retryPendingLogouts: revocations.retry,
      refreshSessionUseCase: RefreshSessionUseCase(
        authRepository: authRepository,
        sessionRepository: sessionRepository,
      ),
      signInWithGoogleUseCase: externalIdentityProvider == null
          ? null
          : SignInWithGoogleUseCase(
              externalIdentityProvider,
              federatedRepository,
              sessionRepository,
            ),
      signInWithEmailUseCase: emailIdentityProvider == null
          ? null
          : SignInWithEmailUseCase(
              emailIdentityProvider,
              federatedRepository,
              sessionRepository,
            ),
      completeIndividualOnboardingUseCase: firebaseSession == null
          ? null
          : CompleteIndividualOnboardingUseCase(
              firebaseSession,
              federatedRepository,
              sessionRepository,
            ),
      sessionRepository: sessionRepository,
      graphQlClient: graphQlClient,
    );
  }

  final LoginUseCase loginUseCase;
  final Future<bool> Function(String, String) completeRequiredPasswordChange;
  final Future<bool> Function(String, String, String) changeMyPassword;
  final Future<String> Function(String) requestAccountDeletion;
  final LogoutUseCase logoutUseCase;
  final Future<void> Function() retryPendingLogouts;
  final RefreshSessionUseCase refreshSessionUseCase;
  final SessionRepository sessionRepository;
  final SignInWithGoogleUseCase? signInWithGoogleUseCase;
  final SignInWithEmailUseCase? signInWithEmailUseCase;
  final CompleteIndividualOnboardingUseCase?
  completeIndividualOnboardingUseCase;
  final GraphQlClient _graphQlClient;
  bool _isDisposed = false;

  bool get isDisposed => _isDisposed;

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _graphQlClient.close();
  }
}
