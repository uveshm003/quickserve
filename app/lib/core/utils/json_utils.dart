/// Readers for JSON from the server. A missing field or one of the wrong type gives a safe default
/// instead of a crash.
typedef Json = Map<String, dynamic>;

Json asJson(Object? value) => value is Map ? value.map((key, v) => MapEntry('$key', v)) : <String, dynamic>{};

String asString(Object? value, [String fallback = '']) => value == null || value is Map || value is List ? fallback : '$value';

int asInt(Object? value) => switch (value) {
  final num n when n.isFinite => n.round(),
  final String s => num.tryParse(s)?.round() ?? 0,
  _ => 0,
};

double asDouble(Object? value) => switch (value) {
  final num n when n.isFinite => n.toDouble(),
  final String s => double.tryParse(s) ?? 0,
  _ => 0,
};

/// Reads a list of objects, leaving out entries that are not objects.
List<T> asListOf<T>(Object? value, T Function(Json json) read) => value is List
    ? [
        for (final item in value)
          if (item is Map) read(asJson(item)),
      ]
    : <T>[];
