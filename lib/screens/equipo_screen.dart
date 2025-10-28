import 'package:flutter/material.dart';
import '../core/EquipoPokemon.dart';
import '../core/text_styles.dart';

class EquipoScreen extends StatefulWidget {
  const EquipoScreen({super.key});

  @override
  State<EquipoScreen> createState() => _EquipoScreenState();
}

class _EquipoScreenState extends State<EquipoScreen> {
  @override
  Widget build(BuildContext context) {
    final equipo = TeamService.instance.entrenador.equipo;

    return Scaffold(
      backgroundColor: const Color.fromARGB(221, 33, 16, 105),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(33, 32, 16, 105),
        title: Text('Mi Equipo Pokémon', style: TextStyles.titleText),
      ),
      body: equipo.pokemons.isEmpty
          ? const Center(
              child: Text(
                'No hay Pokémon en tu equipo',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: equipo.pokemons.length,
              itemBuilder: (context, index) {
                final pokemon = equipo.pokemons[index];
                return Card(
                  color: const Color.fromARGB(248, 73, 143, 32),
                  child: ListTile(
                    leading: Image.network(pokemon.imagenPokemon),
                    title: Text(
                      pokemon.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Tipos: ${pokemon.tipo.join(", ")}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          equipo.remove(pokemon);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}