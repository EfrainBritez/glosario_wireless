import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/term.dart';

/// Lee el glosario desde el JSON incluido en la app (sin servidor).
Future<List<Term>> loadTerms() async {
  final raw = await rootBundle.loadString('assets/data/glosario_wireless.json');
  final list = jsonDecode(raw) as List<dynamic>;
  return list
      .map((e) => Term.fromJson(e as Map<String, dynamic>))
      .toList(growable: false);
}
