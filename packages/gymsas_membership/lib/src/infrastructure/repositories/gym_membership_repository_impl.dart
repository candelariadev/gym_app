import '../../domain/entities/gym_membership.dart';
import '../../domain/membership_access_exception.dart';
import '../../domain/ports/gym_membership_repository.dart';
import '../datasources/gym_membership_graphql_data_source.dart';
import '../dto/gym_membership_dto.dart';

class GymMembershipRepositoryImpl implements GymMembershipRepository {
  const GymMembershipRepositoryImpl({
    required GymMembershipGraphQlDataSource dataSource,
    required String? Function() accessTokenProvider,
  }) : _dataSource = dataSource,
       _accessTokenProvider = accessTokenProvider;

  final GymMembershipGraphQlDataSource _dataSource;
  final String? Function() _accessTokenProvider;

  @override
  Future<GymMembership> getMine() async {
    final token = _accessTokenProvider();
    if (token == null || token.isEmpty) {
      throw const MembershipAccessException();
    }
    final json = await _dataSource.getMine(accessToken: token);
    return GymMembershipDto(json).toDomain();
  }
}
