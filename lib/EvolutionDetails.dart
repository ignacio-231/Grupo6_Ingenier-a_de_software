class Evolutiondetails {
  final String evolvesFrom; // Nombre del Pokémon que evoluciona
  final String evolvesTo;   // Nombre del Pokémon al que evoluciona
  final String trigger;         // El metodo: 'level-up', 'trade', 'use-item', etc.
  final int? minLevel;          // Nivel mínimo requerido (si aplica)
  final String? itemUrl;        // URL del objeto (si aplica)
  final String condition;       // La descripción que se mostrará

  Evolutiondetails({
    required this.evolvesFrom,
    required this.evolvesTo,
    required this.trigger,
    this.minLevel,
    this.itemUrl,
    required this.condition,
  });
}
