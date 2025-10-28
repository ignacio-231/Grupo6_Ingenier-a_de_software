// ignore: file_names
import 'dart:convert';
import 'package:http/http.dart' as http;

class Pokemon {
  final int id;
  final int height;
  final int peso;
  final String name;
  final String imagenPokemon;
  final PokemonStats stats;
  final List<String> tipo;
  final List<PokemonAbility> abilities;
  final String speciesUrl; // URL para obtener la descripción
  String? description; // descripción que se llena después
  final String? sonido;  
  final String? encountersUrl;

  Pokemon({
    required this.id,
    required this.name,
    required this.imagenPokemon,
    required this.stats,
    required this.tipo,
    required this.abilities,
    required this.height,
    required this.peso,
    required this.speciesUrl,
    required this.sonido,
    required this.encountersUrl,
    this.description,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final tiposExtraidos = (json["types"] as List<dynamic>? ?? [])
        .map((typeWrapper) => typeWrapper["type"]["name"] as String)
        .toList();

    final habilidadesExtraidas = (json["abilities"] as List<dynamic>? ?? [])
        .map((abilityWrapper) => PokemonAbility.fromJson(abilityWrapper))
        .toList();
    final cries = json["cries"] as Map<String, dynamic>?;
    final sonido =
        (cries?["latest"] as String?) ?? (cries?["legacy"] as String?);

    final encountersUrl = (json["location_area_encounters"] as String?) ?? "";

    return Pokemon(
      id: json["id"],
      name: json["name"],
      imagenPokemon: json["sprites"]["front_default"],
      stats: PokemonStats.fromJson(json["stats"]),
      tipo: tiposExtraidos,
      abilities: habilidadesExtraidas,
      height: json["height"],
      peso: json["weight"],
      speciesUrl: json["species"]["url"], // URL para obtener descripción
      encountersUrl: encountersUrl,
      sonido: sonido
    );
  }
}

class PokemonStats {
  final int hp;
  final int attack;
  final int specialAttack;
  final int defense;
  final int specialDefense;
  final int speed;

  PokemonStats({
    required this.hp,
    required this.attack,
    required this.specialAttack,
    required this.defense,
    required this.specialDefense,
    required this.speed,
  });

  factory PokemonStats.fromJson(List<dynamic> statsJson) {
    int getStat(String name) {
      return statsJson.firstWhere(
            (s) => s["stat"]["name"] == name,
            orElse: () => {"base_stat": 0},
          )["base_stat"] ??
          0;
    }

    return PokemonStats(
      hp: getStat("hp"),
      attack: getStat("attack"),
      specialAttack: getStat("special-attack"),
      defense: getStat("defense"),
      specialDefense: getStat("special-defense"),
      speed: getStat("speed"),
    );
  }
}

class PokemonAbility {
  final String name;
  final String url;
  String? description; // se completa después

  PokemonAbility({required this.name, required this.url, this.description});

  factory PokemonAbility.fromJson(Map<String, dynamic> json) {
    return PokemonAbility(
      name: (json["ability"]["name"] as String).toLowerCase(),
      url: json["ability"]["url"],
    );
  }
}
