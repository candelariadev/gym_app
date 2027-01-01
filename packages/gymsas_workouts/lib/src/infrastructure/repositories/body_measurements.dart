import 'package:gymsas_api_client/gymsas_api_client.dart';

enum BodyProtocol {
  track('TRACK_ONLY'),
  men('JP3_MEN'),
  women('JP3_WOMEN');

  const BodyProtocol(this.key);
  final String key;
  List<String> get sites => switch (this) {
    BodyProtocol.track => const [],
    BodyProtocol.men => const ['CHEST', 'ABDOMEN', 'THIGH'],
    BodyProtocol.women => const ['TRICEPS', 'SUPRAILIAC', 'THIGH'],
  };
}

typedef BodyMonth = ({DateTime? earliest, List<BodyEntry> entries});

class BodyEntry {
  const BodyEntry({
    required this.date,
    required this.weightKg,
    required this.protocol,
    required this.age,
    required this.folds,
    required this.version,
    this.fatPercent,
  });
  final DateTime date;
  final double weightKg;
  final BodyProtocol protocol;
  final int? age;
  final Map<String, double> folds;
  final int version;
  final double? fatPercent;

  factory BodyEntry.fromJson(Map data) => BodyEntry(
    date: DateTime.parse(data['date'] as String),
    weightKg: (data['weightKg'] as num).toDouble(),
    protocol: BodyProtocol.values.firstWhere((p) => p.key == data['protocol']),
    age: data['ageYears'] as int?,
    version: data['version'] as int,
    fatPercent: (data['fatPercent'] as num?)?.toDouble(),
    folds: {
      for (final f in data['folds'] as List)
        f['site'] as String: (f['mm'] as num).toDouble(),
    },
  );
}

abstract interface class BodyMeasurements {
  Future<bool> enabled();
  Future<BodyMonth> month(DateTime day);
  Future<BodyEntry> save(BodyEntry entry);
}

class GraphQlBodyMeasurements implements BodyMeasurements {
  const GraphQlBodyMeasurements(this.client, this.token);
  final GraphQlClient client;
  final String? Function() token;
  static const fields =
      'date weightKg protocol ageYears folds { site mm } fatPercent version';
  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Future<bool> enabled() async {
    final data = await client.execute(
      document: 'query BodyAccess { myBodyMeasurementAccess { enabled } }',
      accessToken: token(),
    );
    return (data['myBodyMeasurementAccess'] as Map)['enabled'] == true;
  }

  @override
  Future<BodyMonth> month(DateTime day) async {
    final data = await client.execute(
      document:
          r'query BodyCalendar($month:String!,$offset:Int!){myBodyMeasurements(month:$month,offsetMinutes:$offset){earliestDate entries {'
          '$fields}}}',
      variables: {
        'month': _date(day).substring(0, 7),
        'offset': DateTime.now().timeZoneOffset.inMinutes,
      },
      accessToken: token(),
    );
    final calendar = data['myBodyMeasurements'] as Map;
    return (
      earliest: DateTime.tryParse(calendar['earliestDate'] as String? ?? ''),
      entries: [
        for (final value in calendar['entries'] as List)
          BodyEntry.fromJson(value as Map),
      ],
    );
  }

  @override
  Future<BodyEntry> save(BodyEntry entry) async {
    try {
      final data = await client.execute(
        document:
            r'mutation SaveBody($input:BodyMeasurementInput!,$offset:Int!){saveMyBodyMeasurement(input:$input,offsetMinutes:$offset){'
            '$fields}}',
        variables: {
          'offset': DateTime.now().timeZoneOffset.inMinutes,
          'input': {
            'date': _date(entry.date),
            'weightKg': entry.weightKg,
            'protocol': entry.protocol.key,
            'ageYears': entry.age,
            'folds': [
              for (final f in entry.folds.entries)
                {'site': f.key, 'mm': f.value},
            ],
            'expectedVersion': entry.version,
          },
        },
        accessToken: token(),
      );
      return BodyEntry.fromJson(data['saveMyBodyMeasurement'] as Map);
    } on GraphQlException catch (e) {
      if (e.errors.any((item) => item.extensions['httpStatus'] == 409)) {
        throw const BodyEntryConflict();
      }
      if (e.errors.any((item) => item.extensions['httpStatus'] == 429)) {
        throw const BodyMeasurementMonthlyLimit();
      }
      rethrow;
    }
  }
}

class BodyEntryConflict implements Exception {
  const BodyEntryConflict();
}

class BodyMeasurementMonthlyLimit implements Exception {
  const BodyMeasurementMonthlyLimit();
}
