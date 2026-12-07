import 'training_load_formula.dart';

enum TrainingMethodOrigin { base, customized, custom, unknown }

class TrainingMethod {
  const TrainingMethod({
    required this.id,
    required this.nameEs,
    required this.nameEn,
    required this.descriptionEs,
    required this.descriptionEn,
    this.methodologyEs,
    this.methodologyEn,
    this.version,
    this.loadFormula,
    this.origin = TrainingMethodOrigin.unknown,
  });

  final String id;
  final String nameEs;
  final String nameEn;
  final String descriptionEs;
  final String descriptionEn;
  final String? methodologyEs;
  final String? methodologyEn;
  final int? version;
  final TrainingLoadFormula? loadFormula;
  final TrainingMethodOrigin origin;

  String name(String language) => language == 'es' ? nameEs : nameEn;

  String description(String language) =>
      language == 'es' ? descriptionEs : descriptionEn;

  String? methodology(String language) =>
      language == 'es' ? methodologyEs : methodologyEn;
}

typedef LoadTrainingMethods = Future<List<TrainingMethod>> Function();

typedef TrainingMethodText = ({
  String name,
  String description,
  String methodology,
});

class TrainingMethodDraft {
  const TrainingMethodDraft({required this.es, required this.en});

  final TrainingMethodText es;
  final TrainingMethodText en;
}

typedef SaveTrainingMethod =
    Future<TrainingMethod> Function(
      TrainingMethodDraft draft, {
      TrainingMethod? original,
    });
