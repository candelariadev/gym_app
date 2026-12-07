import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:test/test.dart';

void main() {
  const wave = {
    TrainingFormulaInput.baseKg: '40',
    TrainingFormulaInput.loadStepKg: '5',
    TrainingFormulaInput.waveStepKg: '2,5',
    TrainingFormulaInput.firstReps: '8',
    TrainingFormulaInput.repStep: '-2',
    TrainingFormulaInput.waveSize: '3',
    TrainingFormulaInput.waves: '2',
  };

  test('reinicia la secuencia en cada onda y aplica el cambio entre ondas', () {
    final plan = TrainingLoadFormula.waveProgression.calculate(
      wave,
      currentSetCount: 3,
    )!;
    expect(plan.sets.map((set) => set.weightKg), [
      40,
      45,
      50,
      42.5,
      47.5,
      52.5,
    ]);
    expect(plan.sets.map((set) => set.reps), [8, 6, 4, 8, 6, 4]);
    expect(plan.sets.map((set) => set.waveNumber), [1, 1, 1, 2, 2, 2]);
  });

  test('una pauta rechaza conteos, pesos y repeticiones fuera de rango', () {
    final invalid = [
      {TrainingFormulaInput.waveSize: '51'},
      {TrainingFormulaInput.baseKg: '2', TrainingFormulaInput.loadStepKg: '-2'},
      {TrainingFormulaInput.repStep: '-4'},
      {TrainingFormulaInput.waveStepKg: 'NaN'},
    ];
    for (final values in invalid) {
      expect(
        TrainingLoadFormula.waveProgression.calculate({
          ...wave,
          ...values,
        }, currentSetCount: 3),
        isNull,
      );
    }
  });

  test(
    'escalera y pirámide calculan repeticiones sin alterar el peso existente',
    () {
      const ladder = {
        TrainingFormulaInput.firstReps: '4',
        TrainingFormulaInput.repStep: '2',
      };
      const pyramid = {
        TrainingFormulaInput.firstReps: '12',
        TrainingFormulaInput.fewerReps: '2',
      };
      final up = TrainingLoadFormula.repLadder.calculate(
        ladder,
        currentSetCount: 4,
      )!;
      final down = TrainingLoadFormula.fixedPyramid.calculate(
        pyramid,
        currentSetCount: 3,
      )!;
      expect(up.sets.map((set) => set.reps), [4, 6, 8, 10]);
      expect(down.sets.map((set) => set.reps), [12, 10, 8]);
      expect(
        [...up.sets, ...down.sets].every((set) => set.weightKg == null),
        isTrue,
      );
    },
  );

  test('carga constante y cadenas repiten el peso indicado', () {
    const weights = {TrainingFormulaInput.baseKg: '37,5'};
    const chains = {...weights, TrainingFormulaInput.chainsKg: '5'};
    final fixed = TrainingLoadFormula.constantLoad.calculate(
      weights,
      currentSetCount: 2,
    )!;
    final assisted = TrainingLoadFormula.chainLoad.calculate(
      chains,
      currentSetCount: 2,
    )!;
    expect(fixed.sets.map((set) => set.weightKg), [37.5, 37.5]);
    expect(assisted.sets.map((set) => set.chainWeightKg), [5, 5]);
    expect(assisted.sets.map((set) => set.weightKg), [37.5, 37.5]);
  });

  test('las descargas se guardan como bloques dentro de la serie', () {
    const weights = {
      TrainingFormulaInput.baseKg: '50',
      TrainingFormulaInput.dropKg: '7,5',
    };
    const repeated = {
      ...weights,
      TrainingFormulaInput.blocks: '3',
      TrainingFormulaInput.dropBlockReps: '6',
    };
    final single = TrainingLoadFormula.singleDrop.calculate(
      weights,
      currentSetCount: 2,
    )!;
    final drops = TrainingLoadFormula.repeatedDrops.calculate(
      repeated,
      currentSetCount: 2,
    )!;
    expect(single.settings, {
      'dropWeight': ['42.5'],
    });
    expect(drops.settings, {
      'dropLoads': ['42.5', '35.0', '27.5'],
      'dropBlocks': ['6', '6', '6'],
    });
    expect(drops.sets.map((set) => set.weightKg), [50, 50]);
  });

  test('agrupa repeticiones y fija una serie por minuto en EMOM', () {
    final countdown = TrainingLoadFormula.countdownBlocks.calculate({
      TrainingFormulaInput.firstReps: '8',
      TrainingFormulaInput.fewerReps: '2',
      TrainingFormulaInput.blocks: '4',
    }, currentSetCount: 3)!;
    final hundred = TrainingLoadFormula.hundredRepBlocks.calculate({
      TrainingFormulaInput.blockSize: '30',
    }, currentSetCount: 3)!;
    final emom = TrainingLoadFormula.minuteRounds.calculate({
      TrainingFormulaInput.minutes: '7',
    }, currentSetCount: 3)!;
    expect(countdown.settings, {
      'blockReps': ['8', '6', '4', '2'],
    });
    expect(countdown.sets.map((set) => set.reps), [20, 20, 20]);
    expect(hundred.sets.map((set) => set.reps), [100, 100, 100]);
    expect(hundred.settings, {
      'blockReps': ['30', '30', '30', '10'],
    });
    expect(emom.sets, hasLength(7));
    expect(emom.settings, {
      'totalMinutes': ['7'],
    });
  });
}
