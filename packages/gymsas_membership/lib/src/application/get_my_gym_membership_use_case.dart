import '../domain/entities/gym_membership.dart';
import '../domain/ports/gym_membership_repository.dart';

class GetMyGymMembershipUseCase {
  const GetMyGymMembershipUseCase(this._repository);

  final GymMembershipRepository _repository;

  Future<GymMembership> call() => _repository.getMine();
}
