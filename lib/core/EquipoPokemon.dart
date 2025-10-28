import 'package:flutter/foundation.dart';

class Equipo {
  final int maxPokemons = 6;
  final List<dynamic> _pokemons = [];

  List<dynamic> get pokemons => List.unmodifiable(_pokemons);

  String _keyOf(dynamic pokemon) {
    // Intenta usar propiedades comunes (id, name, nombre). Si no existen, usa toString().
    try {
      final d = pokemon as dynamic;
      if (d.id != null) return d.id.toString();
      if (d.name != null) return d.name.toString();
      if (d.nombre != null) return d.nombre.toString();
    } catch (e) {}
    return pokemon.toString();
  }

  bool contains(dynamic pokemon) {
    final key = _keyOf(pokemon);
    return _pokemons.any((p) => _keyOf(p) == key);
  }

  /// Devuelve true si se agregó correctamente.
  bool add(dynamic pokemon) {
    if (contains(pokemon)) return false;
    if (_pokemons.length >= maxPokemons) return false;
    _pokemons.add(pokemon);
    return true;
  }

  bool remove(dynamic pokemon) {
    final key = _keyOf(pokemon);
    final before = _pokemons.length;
    _pokemons.removeWhere((p) => _keyOf(p) == key);
    return _pokemons.length < before;
  }

  void clear() => _pokemons.clear();
}

class Entrenador {
  String nombre;
  Equipo equipo;

  Entrenador({this.nombre = 'Entrenador', Equipo? equipo}) : equipo = equipo ?? Equipo();
}

/// Singleton para manejar el entrenador/equipo desde cualquier parte de la app.
class TeamService {
  TeamService._internal();
  static final TeamService _instance = TeamService._internal();
  factory TeamService() => _instance;
  static TeamService get instance => _instance;

  Entrenador entrenador = Entrenador();
}