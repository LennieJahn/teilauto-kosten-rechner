import 'dart:math';

import 'tariffs.dart';

final _kilometers = RegExp(r'^([0-9]{1,9})(?:[,.]([0-9]{1,3}))?$');

int? parseMeters(String input) {
  final match = _kilometers.firstMatch(input.trim());
  if (match == null) return null;
  return int.parse(match[1]!) * 1000 +
      int.parse((match[2] ?? '').padRight(3, '0'));
}

class Fare {
  const Fare(this.time, this.distance);
  final int time, distance;
  int get total => time + distance;
}

int _round(int value, int divisor) => (value + divisor ~/ 2) ~/ divisor;

Fare? stationFare(Tariff rate, int days, int hours, int? meters) {
  if (days < 0 ||
      days > 10 ||
      hours < 0 ||
      hours > 23 ||
      days + hours == 0 ||
      meters == null ||
      meters < 0 ||
      meters > 999999999999) {
    return null;
  }
  final duration = 24 * days + hours;
  final cost = List.filled(duration + 1, 0);
  // Ein Block kann die verbleibende Buchungszeit vollständig abdecken.
  for (var h = 1; h <= duration; h++) {
    cost[h] = min(
      cost[h - 1] + rate.hour,
      min(cost[max(0, h - 24)] + rate.day, cost[max(0, h - 168)] + rate.week),
    );
  }
  final first = min(meters, firstBandKm * 1000);
  final distance = first * rate.firstKm + (meters - first) * rate.nextKm;
  return Fare(
    _round(cost.last * (100 - discountPercent), 100),
    _round(distance * (100 - discountPercent), 100000),
  );
}

int? distanceCost(int? meters, int centsPerKm) {
  if (meters == null || meters < 0 || meters > 999999999999) return null;
  return _round(meters * centsPerKm, 1000);
}

Fare? cityFare(int? meters) {
  final distance = distanceCost(meters, cityPerKm);
  return distance == null ? null : Fare(2 * cityHourly, distance);
}
