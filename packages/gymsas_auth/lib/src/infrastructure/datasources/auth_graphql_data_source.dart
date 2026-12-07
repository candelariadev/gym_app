import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../dto/token_dto.dart';

class AuthGraphQlDataSource {
  const AuthGraphQlDataSource(this._client);

  static const _loginMutation = r'''
    mutation Login($input: LoginInput!) {
      login(input: $input) {
        token
        expiresAt
        refreshToken
        refreshExpiresAt
      }
    }
  ''';
  static const _refreshMutation = r'''
    mutation RefreshSession($input: RefreshSessionInput!) {
      refreshSession(input: $input) {
        token
        expiresAt
        refreshToken
        refreshExpiresAt
      }
    }
  ''';

  final GraphQlClient _client;

  Future<String> requestAccountDeletion(String accessToken) async {
    final data = await _client.execute(
      document: 'mutation { requestAccountDeletion }',
      accessToken: accessToken,
    );
    final reference = data['requestAccountDeletion'];
    if (reference is! String || reference.isEmpty) {
      throw StateError('Missing account deletion reference');
    }
    return reference;
  }

  Future<TokenDto> login({
    required String user,
    required String password,
  }) async {
    final data = await _client.execute(
      document: _loginMutation,
      variables: {
        'input': {'user': user, 'password': password, 'source': 'MOBILE_APP'},
      },
    );
    return TokenDto.fromJson(data['login'] as Map<String, dynamic>);
  }

  Future<bool> completeRequiredPasswordChange(
    String challengeToken,
    String newPassword,
  ) async {
    final data = await _client.execute(
      document:
          r'''mutation CompleteRequiredPasswordChange($challengeToken: String!, $newPassword: String!) {
        completeRequiredPasswordChange(challengeToken: $challengeToken, newPassword: $newPassword)
      }''',
      variables: {'challengeToken': challengeToken, 'newPassword': newPassword},
    );
    return data['completeRequiredPasswordChange'] == true;
  }

  Future<bool> changeMyPassword(
    String accessToken,
    String currentPassword,
    String newPassword,
  ) async {
    final data = await _client.execute(
      document:
          r'''mutation ChangeMyPassword($currentPassword: String!, $newPassword: String!) {
        changeMyPassword(currentPassword: $currentPassword, newPassword: $newPassword)
      }''',
      variables: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
      accessToken: accessToken,
    );
    return data['changeMyPassword'] == true;
  }

  Future<TokenDto> refresh(String refreshToken) async {
    final data = await _client.execute(
      document: _refreshMutation,
      variables: {
        'input': {'refreshToken': refreshToken},
      },
    );
    return TokenDto.fromJson(data['refreshSession'] as Map<String, dynamic>);
  }
}
