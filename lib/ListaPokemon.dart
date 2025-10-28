import "package:flutter/material.dart";
import "package:http/http.dart" as http;
import "package:pokedex/Generaciones.dart";
import "package:pokedex/components/filtroTipo.dart";
import "package:pokedex/components/filtroGeneracion.Dart";
import "package:pokedex/core/text_styles.dart";
import "dart:convert";
import "Pokemon.dart";
import "components/TarjetaPokemon.dart";
import "dart:async";

void main() {
  runApp(const ListaPokemon());
}

class ListaPokemon extends StatefulWidget {
  const ListaPokemon({super.key});

  @override
  State<ListaPokemon> createState() => _ListaPokemonState();
}

class _ListaPokemonState extends State<ListaPokemon> {
  List<String> listaPokemon = [];
  String filtro = "";

  String filtroTipoActual = "Todos";
  final List<String> tiposPokemonDisponibles = [
    'Todos',
    'normal',
    'fire',
    'water',
    'grass',
    'electric',
    'ice',
    'fighting',
    'poison',
    'ground',
    'flying',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'steel',
    'fairy',
  ];

  Generaciones filtroGeneracionActual = Generaciones.noGeneracion;

  int cantidadMostrada = 100;
  final int paso = 100;
  final int maximo = 10000;
  final ScrollController _scrollController = ScrollController();

  List<Pokemon> _pokemonesFiltrados = [];
  late StreamController<List<Pokemon>> _streamController;
  bool _estaCargando = false;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _streamController = StreamController<List<Pokemon>>.broadcast();
    listaNombres();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        _cargarMas();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _streamController.close();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> listaNombres() async {
    final url1 = Uri.parse(
      "https://pokeapi.co/api/v2/pokemon?limit=100000&offset=0",
    );
    final response = await http.get(url1);
    if (response.statusCode == 200) {
      final data =
          json.decode(response.body)["results"]
              as List<
                dynamic
              >; //Función que actualiza en base al json. Printea la cantidad de Pokemones seleccionados.
      setState(() {
        listaPokemon = data
            .map((x) => x["name"].toString().toLowerCase())
            .toList();
      });
      _actualizarLista(cambiaFiltro: true);
    } else {
      throw Exception("Error al cargar el Pokémon");
    }
  }

  Future<void> fetchAbilityDescriptions(Pokemon pokemon) async {
    for (final ability in pokemon.abilities) {
      final response = await http.get(Uri.parse(ability.url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final entry = (data["effect_entries"] as List).firstWhere(
          (e) => e["language"]["name"] == "en",
          orElse: () => null,
        );
        if (entry != null) {
          ability.description = entry["short_effect"];
        }
      }
    }
  }

  void _cargarMas() {
    final filtrados = listaPokemon
        .where((p) => p.toLowerCase().contains(filtro))
        .toList();

    if(_estaCargando || cantidadMostrada >= filtrados.length) 
      return;
    
    setState(() {
      cantidadMostrada = (cantidadMostrada + paso).clamp(
        0, 
        filtrados.length,
      );
    });
    _actualizarLista(cambiaFiltro: false);
  }

  Future<Pokemon?> _buscarPokemonEnvoltura(String nombre) async {
    try{
      return await buscarPokemon(nombre);
    }catch(e){
      print("Error ($e) al buscar a $nombre");
      return null;
    }
  }

  Future<Pokemon?> buscarPokemon(String name) async {
    final url = Uri.parse("https://pokeapi.co/api/v2/pokemon/$name");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(
        response.body,
      ); //Función que actualiza en base al json. Printea la cantidad de Pokemones seleccionados.

      Pokemon pokemon = Pokemon.fromJson(data);

      if (filtroTipoActual == "Todos" &&
          filtroGeneracionActual == Generaciones.noGeneracion) {
        //"Todos" vendria siendo no aplicar filtro
        return pokemon;
      } else if (filtroTipoActual != "Todos" &&
          filtroGeneracionActual == Generaciones.noGeneracion) {
        // Se aplica los filtrsos respectivos.
        final tiposPokemon = pokemon.tipo.map((t) => t.toLowerCase()).toList();
        if (tiposPokemon.contains(filtroTipoActual.toLowerCase())) {
          return pokemon;
        }
      } else if (filtroTipoActual == "Todos" &&
          filtroGeneracionActual != Generaciones.noGeneracion) {
        if ((filtroGeneracionActual.min <= pokemon.id) &&
            (pokemon.id <= filtroGeneracionActual.max)) {
          return pokemon;
        }
      } else {
        final tiposPokemon = pokemon.tipo.map((t) => t.toLowerCase()).toList();
        if ((tiposPokemon.contains(filtroTipoActual.toLowerCase())) &&
            ((filtroGeneracionActual.min <= pokemon.id) &&
                (pokemon.id <= filtroGeneracionActual.max))) {
          return pokemon;
        }
      }
    }
    return null;
  }

  Future<void> _actualizarLista({required bool cambiaFiltro}) async {
    if(_estaCargando)
      return;
    
    setState(() {
      _estaCargando = true;
    });
  
    if(cambiaFiltro){    
      setState(() {
        cantidadMostrada = paso;
      });
      _pokemonesFiltrados.clear();
    }

    final filtrados = listaPokemon
      .where((p) => p.toLowerCase().contains(filtro))
      .toList();

    final int comienzo = cambiaFiltro ? 0 : (cantidadMostrada - paso);
    
    if (comienzo >= filtrados.length) {
      setState(() { _estaCargando = false; });
      return;
    }

    final filtradosCargar = filtrados
      .skip(comienzo)
      .take(paso)
      .toList();

    final llamadas = filtradosCargar
      .map((nombre) => _buscarPokemonEnvoltura(nombre))
      .toList();

    final resultados = await Future.wait(llamadas);

    final nuevosPokemones = resultados.whereType<Pokemon>().toList();

    _pokemonesFiltrados.addAll(nuevosPokemones);

    _streamController.add(_pokemonesFiltrados);

    setState(() {
      _estaCargando = false;
    });

    if (nuevosPokemones.isEmpty || 
        _pokemonesFiltrados.length < cantidadMostrada) 
    {
      _cargarMas(); 
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      filtro = value.toLowerCase();
    });

    _debounce?.cancel();
    
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _actualizarLista(cambiaFiltro: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Color.fromARGB(221, 33, 16, 105),
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              _searchFocusNode.unfocus();
              Navigator.of(context).maybePop();
            },
          ),
          backgroundColor: Color.fromARGB(33, 32, 16, 105),
          title: SizedBox(
            height: 42,
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              autofocus: true,
              style: TextStyles.menu,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color.fromARGB(248, 73, 143, 32),
                hintText: "Buscar Pokémon...",
                hintStyle: TextStyles.menu,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none
                ),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(

                color: const Color.fromARGB(248, 73, 143, 32),
                child: filtroTipo(filtroSeleccionado: filtroTipoActual, opciones: tiposPokemonDisponibles, funcionSeleccion: (nuevoTipo) { 
                      if (_estaCargando) return;
                      _searchFocusNode.unfocus();
                      setState(() {
                        filtroTipoActual = nuevoTipo; //  Actualiza el estado del padre 
                      });
                      _actualizarLista(cambiaFiltro: true);
                    }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                color: const Color.fromARGB(248, 73, 143, 32),
                child: filtroGeneracion(
                  filtroSeleccionado: filtroGeneracionActual,
                  funcionSeleccion: (nuevaGen) {
                    if (_estaCargando) return;
                    _searchFocusNode.unfocus();
                    setState(() {
                      filtroGeneracionActual = nuevaGen;
                      cantidadMostrada = paso;
                    });
                    _actualizarLista(cambiaFiltro: true);
                  },
                ),
              ),
            ),
          ],
          bottom: _estaCargando 
            ? PreferredSize(
                preferredSize: Size.fromHeight(4.0), // Altura de la barra
                child: LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(const Color.fromARGB(155, 179, 27, 27)),
              ),
            )
          : null,
        ),

        body: listaPokemon.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : StreamBuilder<List<Pokemon>>(
                stream: _streamController.stream,
                initialData: _pokemonesFiltrados,
                builder: (context, snapshot) {
                  final pokemones = snapshot.data!;

                  if(pokemones.isEmpty){
                    if(_estaCargando)  
                      return const Center(child: CircularProgressIndicator());
                    else if(filtro.isNotEmpty)
                      return const Center(child: Text("No se encontraron Pokemones con dichos filtros."));
                  }

                  return Padding(
                    padding: EdgeInsetsGeometry.all(15.0),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 200),
                      controller: _scrollController,
                      itemCount: pokemones.length + (_estaCargando ? 1 : 0),
                      itemBuilder: (context, index) {
                        
                        if(index == pokemones.length)
                          return const Center(child: CircularProgressIndicator());
                    
                        final pokemon = pokemones[index];
                        return Padding(
                          padding: const EdgeInsets.all(20),
                          child: PokemonCard(pokemon: pokemon),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
