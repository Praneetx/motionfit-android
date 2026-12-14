import 'dart:collection';

class _Sample {
  const _Sample(this.atMs, this.steps);

  final int atMs;
  final int steps;
}

/// Rolling 30-second cadence estimate built from TYPE_STEP_COUNTER deltas.
class CadenceTracker {
  CadenceTracker({
    this.windowMs = 30000,
    this.minimumWindowMs = 5000,
    this.minimumSamples = 2,
  });

  final int windowMs;
  final int minimumWindowMs;
  final int minimumSamples;

  final ListQueue<_Sample> _samples = ListQueue<_Sample>();
  int? _lastRaw;
  int? _firstReadingMs;
  bool _hasValidData = false;

  /// Clears all history; the next reading starts a new baseline.
  void reset() {
    _samples.clear();
    _lastRaw = null;
    _firstReadingMs = null;
    _hasValidData = false;
  }

  /// Adds a raw counter reading and returns cadence in steps per minute, or
  /// null while there is not enough data. Duplicate readings are harmless.
  int? onReading(int rawSteps, int nowMs) {
    final now = nowMs < 0 ? 0 : nowMs;
    final raw = rawSteps < 0 ? 0 : rawSteps;
    final previous = _lastRaw;

    if (previous == null) {
      _lastRaw = raw;
      _firstReadingMs = now;
      return null;
    }

    if (raw < previous) {
      reset();
      _lastRaw = raw;
      _firstReadingMs = now;
      return null;
    }

    final delta = raw - previous;
    _lastRaw = raw;
    if (delta > 0) {
      _samples.addLast(_Sample(now, delta));
    }
    return cadenceAt(now);
  }

  /// Returns the current rolling estimate without adding a sample.
  int? cadenceAt(int nowMs) {
    final now = nowMs < 0 ? 0 : nowMs;
    final first = _firstReadingMs;
    if (first == null) {
      return null;
    }
    if (now < first) {
      return null;
    }

    _prune(now);
    if (now - first < minimumWindowMs) {
      return null;
    }

    if (!_hasValidData) {
      if (_samples.length < minimumSamples) {
        return null;
      }
      _hasValidData = true;
    }

    final windowStart = first > now - windowMs ? first : now - windowMs;
    final durationMs = now - windowStart;
    if (durationMs <= 0) {
      return null;
    }

    var stepsInWindow = 0;
    for (final sample in _samples) {
      stepsInWindow += sample.steps;
    }
    return ((stepsInWindow * 60000.0) / durationMs).round();
  }

  void _prune(int nowMs) {
    final cutoff = nowMs - windowMs;
    while (_samples.isNotEmpty && _samples.first.atMs < cutoff) {
      _samples.removeFirst();
    }
  }
}
