import 'package:drift/drift.dart';

/// Converts UTC instants to the schema's integer Unix milliseconds.
final class UtcMilliseconds extends TypeConverter<DateTime, int> {
  const UtcMilliseconds();
  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);
  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}
