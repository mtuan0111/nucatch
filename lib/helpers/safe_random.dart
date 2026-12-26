import 'dart:math';

/// The largest bound [Random.nextInt] accepts (2^32); anything above throws
/// a `RangeError`.
const int _kNextIntLimit = 1 << 32;

/// Two 31-bit draws composed into one value in `[0, 2^62)`.
const int _kComposedBound = 1 << 62;

/// A uniform random int in `[0, max)` for any `max` in `1 .. 2^62`, unlike
/// [Random.nextInt], which throws for `max > 2^32` (a 10+ digit answer).
///
/// Small bounds go straight to [Random.nextInt] (same draws as before); larger
/// ones compose two bounded 31-bit draws and reject the top sliver of the
/// range that would bias the modulo.
int randomBelow(Random random, int max) {
  if (max <= 0 || max > _kComposedBound) {
    throw RangeError.range(max, 1, _kComposedBound, 'max');
  }
  if (max <= _kNextIntLimit) return random.nextInt(max);
  final limit = _kComposedBound - _kComposedBound % max;
  while (true) {
    final value = (random.nextInt(1 << 31) << 31) | random.nextInt(1 << 31);
    if (value < limit) return value % max;
  }
}

/// A uniform random int in `[min, max]` (both inclusive), built on
/// [randomBelow].
int randomInRange(Random random, int min, int max) =>
    min + randomBelow(random, max - min + 1);
