import 'dart:math';

/// Generates ids for medicines and doctors that no existing item uses.
///
/// Ids stay below [maxId] because notification ids are built as
/// `id * 1000 + n` and Android requires them to fit in a 32-bit int.
class IdGenerator {
  IdGenerator([Random? random]) : _random = random ?? Random.secure();

  static const int maxId = 2000000;
  final Random _random;

  int next(Iterable<int> existingIds) {
    final taken = existingIds.toSet();
    for (var attempt = 0; attempt < 1000; attempt++) {
      final candidate = _random.nextInt(maxId) + 1;
      if (!taken.contains(candidate)) return candidate;
    }
    // Practically unreachable; fall back to the first free id.
    var candidate = 1;
    while (taken.contains(candidate)) {
      candidate++;
    }
    return candidate;
  }
}
