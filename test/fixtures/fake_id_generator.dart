import 'package:rasid/core/ids/id_generator.dart';

final class FakeIdGenerator implements IdGenerator {
  FakeIdGenerator(Iterable<String> ids) : _ids = ids.iterator;
  final Iterator<String> _ids;

  @override
  String next() {
    if (!_ids.moveNext()) throw StateError('No fixture IDs remaining.');
    return _ids.current;
  }
}
