import '../entities/gym_membership.dart';

abstract interface class GymMembershipRepository {
  Future<GymMembership> getMine();
}
