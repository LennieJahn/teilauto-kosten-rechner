# teilAuto Rechner

Persönlicher Offline-Kostenrechner für Android und Windows. Eine Seite vergleicht sechs Fahrzeugklassen im Vielfahrertarif mit zwei separaten Cityflitzer-Kurzfahrten. Tage, Stunden und die gesamte Strecke lassen sich direkt ändern. Alle Ergebnisse beziehen sich auf die einzelne Fahrt.

## Einrichten und starten

Flutter 3.50.1 mit Dart 3.14 wurde für dieses Projekt verwendet. Das Verzeichnis `flutter/bin` zum PATH hinzufügen. Für Android werden ein Android-SDK mit Build-Tools und ein kompatibles JDK benötigt. Für Windows benötigt Flutter Visual Studio mit der Workload „Desktopentwicklung mit C++“ einschließlich Windows-SDK und CMake.

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run -d windows
# Alternativ die Android-Geräte-ID aus „flutter devices“ einsetzen
flutter run -d <Android-Geräte-ID>
```

## Prüfen und bauen

```sh
dart format lib test
flutter analyze
flutter test
flutter build apk --release
flutter build windows --release
```

Die Android-APK liegt nach erfolgreichem Build unter `build/app/outputs/flutter-apk/app-release.apk`. Für die persönliche Installation verwendet das Projekt den lokalen Android-Debugschlüssel. Für den Windows-x64-Build den vollständigen Ordner `build/windows/x64/runner/Release` mit EXE, DLLs und Daten weitergeben.

## Tarifdaten und Rechenregeln

Preise in ganzen Cent, Rabatt, Staffelgrenze, Quellen und Gültigkeitsdatum stehen in [lib/tariffs.dart](lib/tariffs.dart). Bei Preisänderungen diese Werte anhand der neuen Preislisten ersetzen, die Referenzfälle unter [test](test) aktualisieren, Tests ausführen und die Apps neu bauen.

- **teilAuto:** Die günstigste Kombination aus Stunden-, 24-Stunden- und 7-Tage-Blöcken deckt die ganze Buchungsdauer ab. Ein letzter Block darf über das Buchungsende hinausreichen. teilAuto beschreibt die Tageskappung auch in einer älteren Erläuterung. Die Übertragung auf angebrochene Wochen und kombinierte Blöcke ist eine Modellannahme für 2027. [Erläuterung zur Tageskappung](https://teilauto.net/beitrag/teilauto-fuer-sparfuechse)
- **Kilometer:** Die ersten 199 km und die darüber hinausgehende Strecke werden getrennt zum jeweiligen Rahmentarif berechnet. Auf Zeitpreis und aufsummierte Streckenkosten kommen jeweils 20 % Rabatt. Es gibt keinen gesonderten Nachtsatz. [Privatkundentarife ab Januar 2027](https://teilauto.net/files/teilauto/Downloads/Preislisten/teilauto-preisliste-Privatkundentarife_2027-01.pdf)
- **Rundungsannahme:** Die Eingabe erlaubt bis zu drei Nachkommastellen in Kilometern. Intern sind alle Strecken ganzzahlige Meter. Die App rundet Zeit- und Kilometerbetrag jeweils am Ende kaufmännisch auf Cent und addiert die beiden angezeigten Werte. Die genaue Rechnungsrundung und Behandlung von Teilkilometern sind in den Preislisten nicht spezifiziert.
- **Cityflitzer:** Hin- und Rückfahrt dauern jeweils höchstens eine Stunde. Nach jeder Fahrt erfolgt eine Rückgabe im Geschäftsgebiet. Die erste angefangene Stunde wird je Fahrt voll berechnet. Für beide Fahrten zusammen ergeben sich 6,40 € plus 0,35 €/km. [Cityflitzer-Preisliste Januar 2027](https://teilauto.net/files/teilauto/Downloads/Preislisten/cityflitzer-Preisliste_2027-01.pdf) · [Abrechnung der ersten Stunde](https://cityflitzer.de/hilfe-detail/wie-erfolgt-die-abrechnung-bei-cityflitzer-2)

Der Privatwagen-Vergleich unter den Cityflitzer-Kosten multipliziert die Gesamtstrecke mit 0,38 €/km und 0,30 €/km. Die Buchungsdauer spielt für diese beiden Vergleichswerte keine Rolle.

## Lokaler Prüfstand

Formatierung, statische Analyse und alle sieben Unit- und Widget-Tests bestanden. Die Release-APK 0.2.0 wurde im Android-Emulator (API 36) installiert. Bei 20 km zeigte der Privatwagen-Vergleich 7,60 € und 6,00 € an.

Der Windows-x64-Release 0.2.0 wurde mit den Visual Studio 2022 Build Tools gebaut. Beim lokalen Starttest öffnete die EXE ein ansprechbares Hauptfenster mit dem Titel „teilAuto Rechner“. Das vollständige Paket liegt unter `build/windows/teilAuto-Rechner-0.2.0-windows-x64.zip`. Zum Starten das ZIP entpacken und `teilauto_rechner.exe` im entpackten Ordner öffnen.
