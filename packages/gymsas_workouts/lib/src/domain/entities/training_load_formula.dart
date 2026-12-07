typedef TrainingFormulaSet = ({
  int? reps,
  double? weightKg,
  double? chainWeightKg,
  int? waveNumber,
});

typedef TrainingFormulaPlan = ({
  List<TrainingFormulaSet> sets,
  Map<String, List<String>> settings,
});

enum TrainingFormulaInput {
  baseKg(0, 10000, decimal: true),
  loadStepKg(-10000, 10000, decimal: true),
  waveStepKg(-10000, 10000, decimal: true),
  chainsKg(0, 10000, decimal: true),
  dropKg(0, 10000, decimal: true, exclusiveMinimum: true),
  firstReps(1, 1000),
  repStep(-999, 999),
  fewerReps(1, 999),
  waveSize(2, 100),
  waves(1, 50),
  blocks(1, 20),
  blockSize(5, 100),
  dropBlockReps(1, 1000),
  minutes(1, 100);

  const TrainingFormulaInput(
    this.min,
    this.max, {
    this.decimal = false,
    this.exclusiveMinimum = false,
  });

  final int min;
  final int max;
  final bool decimal;
  final bool exclusiveMinimum;

  String get settingKey =>
      'formula${name[0].toUpperCase()}${name.substring(1)}';

  num? parse(String raw) {
    final text = raw.trim();
    final value = decimal
        ? double.tryParse(text.replaceAll(',', '.'))
        : int.tryParse(text);
    if (value == null || !value.isFinite || value > max) return null;
    if (value < min || (exclusiveMinimum && value == min)) return null;
    return value;
  }
}

enum TrainingLoadFormula {
  linearAscending('LINEAR_ASCENDING', []),
  waveProgression('WAVE_PROGRESSION', [
    TrainingFormulaInput.baseKg,
    TrainingFormulaInput.loadStepKg,
    TrainingFormulaInput.waveStepKg,
    TrainingFormulaInput.firstReps,
    TrainingFormulaInput.repStep,
    TrainingFormulaInput.waveSize,
    TrainingFormulaInput.waves,
  ]),
  repLadder('REP_LADDER', [
    TrainingFormulaInput.firstReps,
    TrainingFormulaInput.repStep,
  ]),
  fixedPyramid('FIXED_PYRAMID', [
    TrainingFormulaInput.firstReps,
    TrainingFormulaInput.fewerReps,
  ]),
  chainLoad('CHAIN_LOAD', [
    TrainingFormulaInput.baseKg,
    TrainingFormulaInput.chainsKg,
  ]),
  constantLoad('CONSTANT_LOAD', [TrainingFormulaInput.baseKg]),
  singleDrop('SINGLE_DROP', [
    TrainingFormulaInput.baseKg,
    TrainingFormulaInput.dropKg,
  ]),
  repeatedDrops('REPEATED_DROPS', [
    TrainingFormulaInput.baseKg,
    TrainingFormulaInput.dropKg,
    TrainingFormulaInput.blocks,
    TrainingFormulaInput.dropBlockReps,
  ]),
  countdownBlocks('COUNTDOWN_BLOCKS', [
    TrainingFormulaInput.firstReps,
    TrainingFormulaInput.fewerReps,
    TrainingFormulaInput.blocks,
  ]),
  hundredRepBlocks('HUNDRED_REP_BLOCKS', [TrainingFormulaInput.blockSize]),
  minuteRounds('MINUTE_ROUNDS', [TrainingFormulaInput.minutes]);

  const TrainingLoadFormula(this.code, this.inputs);

  final String code;
  final List<TrainingFormulaInput> inputs;

  TrainingFormulaInput? get activationInput => switch (this) {
    repLadder => TrainingFormulaInput.repStep,
    fixedPyramid || countdownBlocks => TrainingFormulaInput.fewerReps,
    _ => inputs.firstOrNull,
  };

  bool get setsCountIsCalculated =>
      this == waveProgression || this == minuteRounds;

  static TrainingLoadFormula? fromCode(Object? code) =>
      values.where((formula) => formula.code == code).firstOrNull;

  double weightForSet({
    required double initialKg,
    required double incrementKg,
    required int index,
  }) => _roundWeight(initialKg + incrementKg * index);

  TrainingFormulaPlan? calculate(
    Map<TrainingFormulaInput, String> input, {
    required int currentSetCount,
  }) {
    if (inputs.isEmpty || currentSetCount < 1 || currentSetCount > 100) {
      return null;
    }
    final numbers = <TrainingFormulaInput, num>{};
    for (final key in inputs) {
      final value = key.parse(input[key] ?? '');
      if (value == null) return null;
      numbers[key] = value;
    }

    int integer(TrainingFormulaInput key) => numbers[key]!.toInt();
    double decimal(TrainingFormulaInput key) => numbers[key]!.toDouble();

    final setsCount = switch (this) {
      waveProgression =>
        integer(TrainingFormulaInput.waveSize) *
            integer(TrainingFormulaInput.waves),
      minuteRounds => integer(TrainingFormulaInput.minutes),
      _ => currentSetCount,
    };
    if (setsCount > 100) return null;
    final repsByBlock = switch (this) {
      countdownBlocks => List.generate(
        integer(TrainingFormulaInput.blocks),
        (index) =>
            integer(TrainingFormulaInput.firstReps) -
            index * integer(TrainingFormulaInput.fewerReps),
      ),
      hundredRepBlocks => [
        for (
          var total = 0;
          total < 100;
          total += integer(TrainingFormulaInput.blockSize)
        )
          (100 - total).clamp(1, integer(TrainingFormulaInput.blockSize)),
      ],
      _ => const <int>[],
    };
    final repsTotal = repsByBlock.fold(0, (total, reps) => total + reps);
    if (repsTotal > 1000 || repsByBlock.any((reps) => reps < 1)) return null;

    final sets = <TrainingFormulaSet>[];
    for (var index = 0; index < setsCount; index++) {
      int? reps;
      double? weight;
      double? chains;
      int? wave;
      switch (this) {
        case waveProgression:
          final size = integer(TrainingFormulaInput.waveSize);
          final position = index % size;
          wave = index ~/ size + 1;
          reps =
              integer(TrainingFormulaInput.firstReps) +
              position * integer(TrainingFormulaInput.repStep);
          weight = _roundWeight(
            decimal(TrainingFormulaInput.baseKg) +
                position * decimal(TrainingFormulaInput.loadStepKg) +
                (wave - 1) * decimal(TrainingFormulaInput.waveStepKg),
          );
        case repLadder:
          final step = integer(TrainingFormulaInput.repStep);
          if (step == 0) return null;
          reps = integer(TrainingFormulaInput.firstReps) + index * step;
        case fixedPyramid:
          reps =
              integer(TrainingFormulaInput.firstReps) -
              index * integer(TrainingFormulaInput.fewerReps);
        case chainLoad:
          weight = decimal(TrainingFormulaInput.baseKg);
          chains = decimal(TrainingFormulaInput.chainsKg);
        case constantLoad || singleDrop || repeatedDrops:
          weight = decimal(TrainingFormulaInput.baseKg);
        case countdownBlocks || hundredRepBlocks:
          reps = repsTotal;
        default:
          break;
      }
      if ((reps != null && (reps < 1 || reps > 1000)) ||
          (weight != null && (weight < 0 || weight > 10000))) {
        return null;
      }
      sets.add((
        reps: reps,
        weightKg: weight,
        chainWeightKg: chains,
        waveNumber: wave,
      ));
    }

    final settings = <String, List<String>>{};
    switch (this) {
      case singleDrop || repeatedDrops:
        final initial = decimal(TrainingFormulaInput.baseKg);
        final difference = decimal(TrainingFormulaInput.dropKg);
        final count = this == singleDrop
            ? 1
            : integer(TrainingFormulaInput.blocks);
        final loads = List.generate(
          count,
          (index) => _roundWeight(initial - (index + 1) * difference),
        );
        if (loads.last < 0) return null;
        settings[this == singleDrop ? 'dropWeight' : 'dropLoads'] = loads
            .map((weight) => weight.toString())
            .toList(growable: false);
        if (this == repeatedDrops) {
          settings['dropBlocks'] = List.filled(
            count,
            integer(TrainingFormulaInput.dropBlockReps).toString(),
          );
        }
      case countdownBlocks || hundredRepBlocks:
        settings['blockReps'] = repsByBlock
            .map((reps) => reps.toString())
            .toList(growable: false);
      case minuteRounds:
        settings['totalMinutes'] = [
          integer(TrainingFormulaInput.minutes).toString(),
        ];
      default:
        break;
    }
    return (sets: sets, settings: settings);
  }

  static double _roundWeight(double weight) =>
      double.parse(weight.toStringAsPrecision(14));
}
