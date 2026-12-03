const validFrom = '01.01.2027';
const discountPercent = 20;
const firstBandKm = 199;
const privateCarRates = [38, 30]; // Vergleichspauschalen in Cent pro km.
const cityHourly = 320, cityDaily = 3200, cityPerKm = 35;
const sources = [
  'https://teilauto.net/downloads',
  'https://teilauto.net/files/teilauto/Downloads/Preislisten/teilauto-preisliste-Privatkundentarife_2027-01.pdf',
  'https://teilauto.net/files/teilauto/Downloads/Preislisten/cityflitzer-Preisliste_2027-01.pdf',
  'https://cityflitzer.de/hilfe-detail/wie-erfolgt-die-abrechnung-bei-cityflitzer-2',
];

// Alle Preise in Cent vor Rabatt.
class Tariff {
  const Tariff(
    this.name,
    this.hour,
    this.day,
    this.week,
    this.firstKm,
    this.nextKm,
  );
  final String name;
  final int hour, day, week, firstKm, nextKm;
}

const mini = Tariff('Minis', 230, 2300, 13800, 30, 23);
const tariffs = [
  mini,
  Tariff('Kleine / Lieferwagen', 260, 2600, 15600, 31, 23),
  Tariff('Kompakte / Hochdachkombi', 290, 2900, 17400, 37, 25),
  Tariff('Mittelklasse', 320, 3200, 19200, 39, 25),
  Tariff('Busse', 390, 3900, 23400, 47, 31),
  Tariff('Transporter', 480, 4800, 28800, 51, 35),
];
