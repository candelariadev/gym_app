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
