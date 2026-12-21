class AdvisedTrainer {
  const AdvisedTrainer({
    required this.name,
    required this.email,
    required this.bio,
    required this.certifications,
    required this.experience,
  });

  final String name;
  final String email;
  final String bio;
  final List<String> certifications;
  final int experience;

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    return words.take(2).map((word) => word[0]).join().toUpperCase();
  }
}
