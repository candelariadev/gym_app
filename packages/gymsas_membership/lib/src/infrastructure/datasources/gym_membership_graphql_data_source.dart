import 'package:gymsas_api_client/gymsas_api_client.dart';

class GymMembershipGraphQlDataSource {
  const GymMembershipGraphQlDataSource(this._client);

  static const document = r'''
    query MyGymMembership {
      myGymMembership {
        membershipExpiresOn
        userStatus
      }
    }
  ''';

  final GraphQlClient _client;

  Future<Map<String, dynamic>> getMine({required String accessToken}) async {
    final data = await _client.execute(
      document: document,
      accessToken: accessToken,
    );
    final membership = data['myGymMembership'];
    if (membership is! Map<String, dynamic>) {
      throw const FormatException('myGymMembership');
    }
    return membership;
  }
}
