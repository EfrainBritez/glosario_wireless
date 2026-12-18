/// Una cara de la tarjeta (inglés o español).
class TermFace {
  const TermFace({
    required this.abbreviation,
    required this.fullName,
    required this.description,
    required this.example,
  });

  final String abbreviation;
  final String fullName;
  final String description;
  final String example;

  /// En el JSON los términos sin sigla traen "-".
  bool get hasAbbreviation {
    final a = abbreviation.trim();
    return a.isNotEmpty && a != '-';
  }

  /// Texto grande: la sigla, o el nombre completo si no hay sigla.
  String get headline => hasAbbreviation ? abbreviation.trim() : fullName.trim();

  /// Texto mediano: el nombre completo (solo si ya hay sigla arriba).
  String? get subtitle => hasAbbreviation ? fullName.trim() : null;

  bool get hasExample => example.trim().isNotEmpty;
}

/// Un término del glosario con sus dos idiomas.
class Term {
  const Term({required this.en, required this.es});

  final TermFace en;
  final TermFace es;

  factory Term.fromJson(Map<String, dynamic> json) {
    String s(String key) => (json[key] ?? '').toString();

    return Term(
      en: TermFace(
        abbreviation: s('Abbreviation'),
        fullName: s('Full name'),
        description: s('Brief description'),
        example: s('Example or formula'),
      ),
      es: TermFace(
        abbreviation: s('Siglas'),
        fullName: s('Nombre completo'),
        description: s('Descripcion corta'),
        example: s('Ejemplo o formula'),
      ),
    );
  }
}
