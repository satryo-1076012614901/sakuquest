import 'package:drift/drift.dart';
import 'package:sakuquest/domain/models/user_profile.dart';

/// Stores an enum as snake_case text (`incidentFund` -> `incident_fund`).
///
/// Text keeps the database readable for other implementations of the schema,
/// and reordering the Dart enum does not change the meaning of stored data.
class SnakeCaseEnumConverter<T extends Enum> extends TypeConverter<T, String> {
  const SnakeCaseEnumConverter(this.values);

  final List<T> values;

  @override
  T fromSql(String fromDb) =>
      values.firstWhere((value) => _snakeCase(value.name) == fromDb);

  @override
  String toSql(T value) => _snakeCase(value.name);

  static String _snakeCase(String name) => name.replaceAllMapped(
        RegExp('[A-Z]'),
        (match) => '_${match[0]!.toLowerCase()}',
      );
}

/// Stores a moment in time as UTC milliseconds since the Unix epoch.
class UtcDateTimeConverter extends TypeConverter<DateTime, int> {
  const UtcDateTimeConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

/// Stores a calendar date as `yyyy-MM-dd`. There is no time or time zone, so
/// a birth date can never shift by a day when the device changes time zone.
class CalendarDateConverter extends TypeConverter<DateTime, String> {
  const CalendarDateConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb);

  @override
  String toSql(DateTime value) {
    String pad(int number, int width) => number.toString().padLeft(width, '0');
    return '${pad(value.year, 4)}-${pad(value.month, 2)}-${pad(value.day, 2)}';
  }
}

/// Stores the selected profile conditions as comma-separated snake_case text.
class ProfileConditionsConverter
    extends TypeConverter<Set<ProfileCondition>, String> {
  const ProfileConditionsConverter();

  static const _single = SnakeCaseEnumConverter(ProfileCondition.values);

  @override
  Set<ProfileCondition> fromSql(String fromDb) =>
      fromDb.isEmpty ? {} : fromDb.split(',').map(_single.fromSql).toSet();

  @override
  String toSql(Set<ProfileCondition> value) =>
      // Enum order, so equal sets always produce equal text.
      ProfileCondition.values
          .where(value.contains)
          .map(_single.toSql)
          .join(',');
}
