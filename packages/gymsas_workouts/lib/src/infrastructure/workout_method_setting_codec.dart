import '../domain/entities/workout_method_setting.dart';

abstract final class WorkoutMethodSettingCodec {
  static List<WorkoutMethodSetting> read(Object? raw) => raw is List
      ? List.unmodifiable(
          raw.map((item) {
            final setting = item as Map;
            return WorkoutMethodSetting(
              setting['key'] as String,
              List<String>.unmodifiable(setting['values'] as List),
            );
          }),
        )
      : const [];

  static Map<String, Object> write(WorkoutMethodSetting setting) => {
    'key': setting.key,
    'values': setting.values,
  };
}
