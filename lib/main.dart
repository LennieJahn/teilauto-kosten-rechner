import 'dart:math';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'calculator.dart';
import 'tariffs.dart';

void main() => runApp(const CalculatorApp());

final _euros = NumberFormat.currency(locale: 'de_DE', symbol: '€');
String money(int cents) => _euros.format(cents / 100);

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});
  ThemeData theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff267353),
      brightness: brightness,
    ),
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'teilAuto Rechner',
    debugShowCheckedModeBanner: false,
    locale: const Locale('de'),
    supportedLocales: const [Locale('de')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    home: const CalculatorPage(),
  );
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});
  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  int days = 0, hours = 1;
  String distance = '';

  Widget duration(
    String label,
    int value,
    int limit,
    ValueChanged<int> update,
  ) => Expanded(
    child: DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: List.generate(
        limit + 1,
        (n) => DropdownMenuItem(value: n, child: Text('$n')),
      ),
      onChanged: (n) {
        if (n != null) setState(() => update(n));
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final meters = parseMeters(distance);
    final fares = [
      for (final t in tariffs) stationFare(t, days, hours, meters),
    ];
    final city = cityFare(meters);
    final difference = city != null && fares.first != null
        ? city.total - fares.first!.total
        : null;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'teilAuto Rechner',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Vielfahrertarif',
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Gültig ab $validFrom'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        duration('Tage', days, 10, (n) => days = n),
                        const SizedBox(width: 12),
                        duration('Stunden', hours, 23, (n) => hours = n),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Gesamtstrecke',
                        suffixText: 'km',
                        helperText: 'Hin- und Rückweg zusammen',
                        errorMaxLines: 2,
                        errorText: distance.isNotEmpty && meters == null
                            ? 'Bitte 0 bis 999999999 km mit höchstens drei Nachkommastellen eingeben.'
                            : null,
                      ),
                      onChanged: (s) => setState(() => distance = s),
                    ),
                    const SizedBox(height: 20),
                    if (days + hours == 0)
                      const Text(
                        'Für teilAuto bitte eine Buchungsdauer wählen.',
                      ),
                    FareTable(fares: fares),
                    const SizedBox(height: 18),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Cityflitzer – Hin & zurück',
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final (label, value) in [
                                  ('Zeitpreis', city?.time),
                                  ('Kilometerkosten', city?.distance),
                                  ('Gesamtpreis', city?.total),
                                ])
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          label,
                                          style: theme.textTheme.labelMedium,
                                        ),
                                        Text(
                                          value == null ? '—' : money(value),
                                          style: TextStyle(
                                            fontWeight: label == 'Gesamtpreis'
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            if (difference != null) ...[
                              const Divider(height: 24),
                              Text(
                                difference == 0
                                    ? 'Beide Varianten kosten gleich viel.'
                                    : difference < 0
                                    ? 'Cityflitzer ist ${money(-difference)} günstiger als ein Mini.'
                                    : 'Ein Mini ist ${money(difference)} günstiger als zwei Cityflitzer-Fahrten.',
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              'Zwei Fahrten von jeweils maximal einer Stunde, mit Rückgabe im Geschäftsgebiet nach jeder Fahrt. Die Verfügbarkeit bleibt offen.',
                              style: theme.textTheme.bodySmall,
                            ),
                            const Divider(height: 24),
                            Text(
                              'Privatwagen',
                              style: theme.textTheme.titleLarge,
                            ),
                            for (final rate in privateCarRates)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  children: [
                                    Expanded(child: Text('${money(rate)}/km')),
                                    Expanded(
                                      child: Text(
                                        switch (distanceCost(meters, rate)) {
                                          final int cents => money(cents),
                                          null => '—',
                                        },
                                        textAlign: TextAlign.end,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Inoffizieller Kostenrechner · Tarifstand $validFrom',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FareTable extends StatelessWidget {
  const FareTable({super.key, required this.fares});
  final List<Fare?> fares;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final width = max(box.maxWidth, 288.0 * scale);
        final compact = width < 410 * scale;
        TableRow row(List<String> cells, {bool header = false}) => TableRow(
          decoration: BoxDecoration(
            color: header ? theme.colorScheme.surfaceContainerHighest : null,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          children: [
            for (var i = 0; i < cells.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
                child: Text(
                  cells[i],
                  textAlign: i == 0 ? TextAlign.start : TextAlign.end,
                  style:
                      (header
                              ? theme.textTheme.labelMedium
                              : theme.textTheme.bodyMedium)
                          ?.copyWith(
                            fontWeight: header || i == 3
                                ? FontWeight.bold
                                : null,
                          ),
                ),
              ),
          ],
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(1.48),
                1: FlexColumnWidth(.86),
                2: FlexColumnWidth(1.13),
                3: FlexColumnWidth(1),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                row([
                  compact ? 'Fahrzeug-\nklasse' : 'Fahrzeugklasse',
                  'Zeitpreis',
                  compact ? 'Kilometer-\nkosten' : 'Kilometerkosten',
                  compact ? 'Gesamt-\npreis' : 'Gesamtpreis',
                ], header: true),
                for (var i = 0; i < tariffs.length; i++)
                  row([
                    tariffs[i].name,
                    for (final cost in [
                      fares[i]?.time,
                      fares[i]?.distance,
                      fares[i]?.total,
                    ])
                      cost == null ? '—' : money(cost),
                  ]),
              ],
            ),
          ),
        );
      },
    );
  }
}
