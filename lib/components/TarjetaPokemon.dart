import 'package:flutter/material.dart';
import 'package:pokedex/VentanaSeleccionStats.dart';
import 'package:pokedex/VentanaSeleccionStats.dart';
import '../Pokemon.dart';
import 'package:pokedex/core/text_styles.dart';

// clase para
class PokemonCard extends StatefulWidget {
  final Pokemon pokemon;
  final double width;
  final double height;

  const PokemonCard({
    super.key,
    required this.pokemon,
    this.width = 250,
    this.height = 250,
  });

  @override
  State<PokemonCard> createState() => _PokemonCardState();
}

bool seleccionPokemon() {
  return false;
}

class _PokemonCardState extends State<PokemonCard> {
  bool? selectPokemon;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectPokemon = true;
        });
        if (selectPokemon!) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VentanaSeleccion(pokemon: widget.pokemon),
            ),
          );
        }
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/image/pokeballPixelsst.png"),
                fit: BoxFit.contain,
              )
            ),
            ),
          Image.network(
            widget.pokemon.imagenPokemon,
            width: widget.width - 33,
            height: widget.height - 33,
            fit: BoxFit.contain,
          ),

          Positioned(
            bottom: 8,
            child: Text(
              widget.pokemon.name.toUpperCase(),
              style: TextStyles.menu
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Text(widget.pokemon.id.toString(),
              style: TextStyles.menu, 
            ), 
          )
        ],
      ),
    );
  }
}
