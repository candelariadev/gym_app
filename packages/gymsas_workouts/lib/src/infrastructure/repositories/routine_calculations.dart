import 'package:gymsas_api_client/gymsas_api_client.dart';

typedef PlannedVolume = ({Map<String, double> muscles, int unweightedSets});
typedef PlannedSetCount = ({String exerciseId, int sets});

class RoutineCalculations {
  const RoutineCalculations(this._client, this._accessToken);
  final GraphQlClient _client;
  final String? Function() _accessToken;
  static const _volume = 'muscles { key sets } unweightedSets';

  Future<List<double>> workingLoads(
    double referenceKg,
    double firstPercent,
    double stepPoints,
    int sets,
  ) async {
    final Map<String, dynamic> result;
    try {
      result = await _client.execute(
        document:
            r'query WorkingLoads($kg:Float!,$percent:Float!,$step:Float!,$sets:Int!) { routineWorkingLoads(referenceKg:$kg,firstPercent:$percent,stepPoints:$step,sets:$sets) }',
        accessToken: _accessToken(),
        variables: {
          'kg': referenceKg,
          'percent': firstPercent,
          'step': stepPoints,
          'sets': sets,
        },
      );
    } on GraphQlException catch (error) {
      if (error.errors.any((e) => e.extensions['httpStatus'] == 400)) {
        throw ArgumentError('Invalid working load inputs');
      }
      rethrow;
    }
    final loads = (result['routineWorkingLoads'] as List)
        .cast<num>()
        .map((v) => v.toDouble())
        .toList(growable: false);
    if (loads.length != sets ||
        loads.any((w) => !w.isFinite || w < 0 || w > 10000)) {
      throw const FormatException('Invalid working loads');
    }
    return loads;
  }

  Future<PlannedVolume> weeklyVolume(List<PlannedSetCount> counts) async {
    final result = await _client.execute(
      document:
          r'query RoutineVolume($exercises:[PlannedSetCount!]!) { routineWeeklyVolume(exercises:$exercises) {'
          '$_volume} }',
      accessToken: _accessToken(),
      variables: {
        'exercises': [
          for (final c in counts) {'exerciseId': c.exerciseId, 'sets': c.sets},
        ],
      },
    );
    return _readVolume(result['routineWeeklyVolume'] as Map);
  }

  PlannedVolume _readVolume(Map data) => (
    muscles: {
      for (final m in data['muscles'] as List)
        m['key'] as String: (m['sets'] as num).toDouble(),
    },
    unweightedSets: data['unweightedSets'] as int,
  );
}
