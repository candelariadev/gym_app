import 'package:gymsas_api_client/gymsas_api_client.dart';

import 'application/get_my_gym_membership_use_case.dart';
import 'infrastructure/datasources/gym_membership_graphql_data_source.dart';
import 'infrastructure/repositories/gym_membership_repository_impl.dart';

class GymMembershipModule {
  GymMembershipModule._({
    required this.getMyMembership,
    required GraphQlClient client,
  }) : _client = client;

  factory GymMembershipModule.production({
    required String graphQlEndpoint,
    required String? Function() accessTokenProvider,
    GraphQlClient? graphQlClient,
  }) {
    final client =
        graphQlClient ?? HttpGraphQlClient(endpoint: graphQlEndpoint);
    final repository = GymMembershipRepositoryImpl(
      dataSource: GymMembershipGraphQlDataSource(client),
      accessTokenProvider: accessTokenProvider,
    );
    return GymMembershipModule._(
      getMyMembership: GetMyGymMembershipUseCase(repository),
      client: client,
    );
  }

  final GetMyGymMembershipUseCase getMyMembership;
  final GraphQlClient _client;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _client.close();
  }
}
