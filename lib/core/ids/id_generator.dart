import 'package:uuid/uuid.dart';

abstract interface class IdGenerator {
  String next();
}

final class UuidIdGenerator implements IdGenerator {
  const UuidIdGenerator();
  @override
  String next() => const Uuid().v4();
}
