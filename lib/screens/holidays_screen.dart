import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class Holiday {
  final DateTime date;
  final String name;
  const Holiday(this.date, this.name);
  factory Holiday.fromJson(Map<String, dynamic> row) => Holiday(
    DateTime.parse(row['date'] as String),
    row['localName'] as String,
  );
  Map<String, dynamic> toJson() => {
    'date': DateFormat('yyyy-MM-dd').format(date),
    'localName': name,
  };
}

Future<List<Holiday>> loadHolidays(int year, http.Client client) async {
  final response = await client
      .get(Uri.https('date.nager.at', '/api/v3/PublicHolidays/$year/KZ'))
      .timeout(const Duration(seconds: 12));
  if (response.statusCode != 200)
    throw StateError('HTTP ${response.statusCode}');
  final rows = jsonDecode(utf8.decode(response.bodyBytes)) as List;
  return rows.map((r) => Holiday.fromJson(r as Map<String, dynamic>)).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
}

class HolidaysScreen extends StatefulWidget {
  const HolidaysScreen({super.key});
  @override
  State<HolidaysScreen> createState() => _HolidaysState();
}

class _HolidaysState extends State<HolidaysScreen> {
  final client = http.Client();
  final year = DateTime.now().year;
  late Future<List<Holiday>> future = loadHolidays(year, client);
  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Қазақстан мерекелері · $year')),
    body: FutureBuilder<List<Holiday>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError)
          return Center(
            child: FilledButton(
              onPressed: () =>
                  setState(() => future = loadHolidays(year, client)),
              child: const Text('Дерек жүктелмеді. Қайталау'),
            ),
          );
        final rows = snapshot.requireData;
        if (rows.isEmpty)
          return const Center(child: Text('Бұл жылға дерек жоқ'));
        return ListView(
          children: [
            for (final day in rows)
              ListTile(
                leading: const Icon(Icons.event),
                title: Text(day.name),
                subtitle: Text(DateFormat('dd.MM.yyyy').format(day.date)),
              ),
          ],
        );
      },
    ),
  );
}
