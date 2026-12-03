import '../../domain/entities/gym_membership.dart';

class GymMembershipDto {
  const GymMembershipDto(this.json);

  final Map<String, dynamic> json;

  GymMembership toDomain() {
    final rawExpiration = json['membershipExpiresOn'] as String?;
    return GymMembership(
      expiresOn: rawExpiration == null || rawExpiration.isEmpty
          ? null
          : DateTime.parse(rawExpiration),
      userStatus: json['userStatus'] as String? ?? 'INACTIVE',
    );
  }
}
