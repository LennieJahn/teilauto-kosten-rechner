import 'package:flutter_test/flutter_test.dart';
import 'package:teilauto_rechner/calculator.dart';
import 'package:teilauto_rechner/tariffs.dart';

void main() {
  test('Mini – Stunden, angebrochene Tage und Wochen bis zum Maximum', () {
    for (final (days, hours, cents) in [
      (0, 3, 552),
      (0, 9, 1656),
      (0, 10, 1840),
      (0, 13, 1840),
      (1, 6, 2944),
      (1, 13, 3680),
      (5, 9, 10856),
      (5, 10, 11040),
      (6, 0, 11040),
      (7, 0, 11040),
      (7, 5, 11960),
      (8, 13, 14720),
      (10, 23, 18400),
    ]) {
      expect(
        stationFare(mini, days, hours, 0)!.time,
        cents,
        reason: '$days Tage $hours Stunden',
      );
    }
    expect(stationFare(mini, 0, 4, 20000)!.total, 1216);
  });
  test('Rabatt und Staffel aller sechs Klassen bei 201 km', () {
    const expected = [
      (184, 4813),
      (208, 4972),
      (232, 5930),
      (256, 6249),
      (312, 7532),
      (384, 8175),
    ];
    expect(tariffs.length, expected.length);
    for (var i = 0; i < tariffs.length; i++) {
      final fare = stationFare(tariffs[i], 0, 1, 201000)!;
      expect((fare.time, fare.distance), expected[i], reason: tariffs[i].name);
    }
  });
  test(
    'Kilometerstaffel und Rundung erst nach Addition der Streckenanteile',
    () {
      for (final (km, cents) in [
        (198, 4752),
        (199, 4776),
        (200, 4794),
        (201, 4813),
        (10000, 185114),
      ]) {
        expect(stationFare(mini, 0, 1, km * 1000)!.distance, cents);
      }
      expect(cityFare(100)!.distance, 4);
      expect(stationFare(tariffs[1], 0, 1, 100000)!.distance, 2480);
    },
  );
  test('Zwei separate Cityflitzer-Kurzfahrten ohne Rabatt', () {
    final fare = cityFare(20000)!;
    expect((fare.time, fare.distance, fare.total), (640, 700, 1340));
    expect(cityFare(0)!.total, 640);
  });
  test('Kilometereingabe und ungültige Kombinationen', () {
    for (final input in [
      '',
      ' ',
      '-2',
      '1,',
      '1.2.3',
      '1e2',
      'NaN',
      '1,0001',
      '1000000000',
    ]) {
      expect(parseMeters(input), isNull, reason: input);
    }
    expect(parseMeters('0'), 0);
    expect(parseMeters(' 199,125 '), 199125);
    expect(parseMeters('0.2'), 200);
    for (final m in [null, -1, 1000000000000]) {
      expect(stationFare(mini, 1, 0, m), isNull);
      expect(cityFare(m), isNull);
    }
    for (final (d, h) in [(0, 0), (-1, 1), (11, 0), (0, 24), (1, -1)]) {
      expect(stationFare(mini, d, h, 1000), isNull);
    }
  });
}
