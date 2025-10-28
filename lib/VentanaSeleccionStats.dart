import 'dart:math';
import 'package:flutter/material.dart';
import 'package:pokedex/Pokemon.dart';
import 'package:pokedex/core/text_styles.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'core/EquipoPokemon.dart'; // import clave
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:pokedex/EvolutionDetails.dart';

Future<void> fetchAbilityDescriptions(Pokemon pokemon) async {
  for (final ability in pokemon.abilities) {
    try {
      final response = await http.get(Uri.parse(ability.url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final effectEntries = data['effect_entries'] as List<dynamic>;

        // Buscamos la entrada en inglés
        final entry = effectEntries.firstWhere(
          (e) => e['language']['name'] == 'en',
          orElse: () => {'effect': 'Descripción no disponible'},
        );

        // Normalizamos la descripción
        String descripcion = entry['effect'] ?? 'Descripción no disponible';

        // Reemplazamos saltos de línea, saltos de página y múltiples espacios
        descripcion = descripcion
            .replaceAll("\n", " ")
            .replaceAll("\f", " ")
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        ability.description = descripcion;
      } else {
        ability.description = 'Descripción no disponible';
      }
    } catch (e) {
      ability.description = 'Descripción no disponible';
    }
  }
}

Future<String> fetchPokemonDescription(String speciesUrl) async {
  try {
    final response = await http.get(Uri.parse(speciesUrl));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final entries = data['flavor_text_entries'] as List<dynamic>;
      final entry = entries.firstWhere(
        (e) => e['language']['name'] == 'en',
        orElse: () => {'flavor_text': 'Descripción no disponible'},
      );
      return entry['flavor_text'].replaceAll("\n", " ").replaceAll("\f", " ");
    }
  } catch (e) {}
  return 'Descripción no disponible';
}

Future<Map<String, dynamic>> fetchEvolutionChain(String speciesUrl) async {
  // mapa de retorno por defecto en caso de error
  final Map<String, dynamic> errorResult = {
    "names": <String>[],
    "details": <Evolutiondetails>[],
  };

  final speciesResponse = await http.get(Uri.parse(speciesUrl));
  if (speciesResponse.statusCode != 200) return errorResult;

  final speciesData = jsonDecode(speciesResponse.body);
  final String evolutionChainUrl = speciesData['evolution_chain']['url'];

  final evolutionResponse = await http.get(Uri.parse(evolutionChainUrl));
  if (evolutionResponse.statusCode != 200) return errorResult;

  final evolutionData = jsonDecode(evolutionResponse.body);
  final List<String> evolutionNames = [];
  final List<Evolutiondetails> evolutiondetails = [];

  _extractEvolution(evolutionData['chain'], evolutionNames, evolutiondetails);

  return {'names': evolutionNames, 'details': evolutiondetails};
}

Future<Pokemon?> _fetchPokemonData(String name) async {
  try {
    final url = Uri.parse("https://pokeapi.co/api/v2/pokemon/$name");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Pokemon.fromJson(data);
    }
  } catch (e) {
    return null;
  }
  return null;
}

void _extractEvolution(
  Map<String, dynamic> chainLink,
  List<String> pokemonNames,
  List<Evolutiondetails> details,
) {
  final String currentName = chainLink['species']['name'];
  if (!pokemonNames.contains(currentName)) {
    pokemonNames.add(currentName);
  }
  // Iterar sobre las evoluciones a las que puede llegar
  for (final nextEvolution in chainLink['evolves_to'] as List<dynamic>) {
    final evolutiondetails =
        nextEvolution['evolution_details'] as List<dynamic>;
    final nextName = nextEvolution['species']['name'];

    if (evolutiondetails.isNotEmpty) {
      final detailData = evolutiondetails.first;
      final trigger = detailData['trigger']['name'];

      int? level;
      String? itemUrl;
      String conditionDisplay = '';

      if (trigger == 'level-up' && detailData['min_level'] != null) {
        level = detailData['min_level'];
        conditionDisplay = 'Nivel $level';
      } else if (trigger == 'use-item' && detailData['item'] != null) {
        itemUrl = detailData['item']['url'];
        conditionDisplay = 'Usando ${detailData['item']['name']}';
      } else {
        // Para otros triggers (trade, felicidad, hora de día, etc.)
        conditionDisplay = trigger.replaceAll('-', ' ');
      }
      details.add(
        Evolutiondetails(
          evolvesFrom: currentName,
          evolvesTo: nextName,
          trigger: trigger,
          minLevel: level,
          itemUrl: itemUrl,
          condition: conditionDisplay,
        ),
      );
    }
    _extractEvolution(
      nextEvolution as Map<String, dynamic>,
      pokemonNames,
      details,
    );
  }
}

Future<String> fetchItemImageUrl(String itemUrl) async {
  try {
    final response = await http.get(Uri.parse(itemUrl));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['sprites']['default'] as String;
    }
  } catch (e) {}
  return ''; // Devuelve una cadena vacía si falla
}

class VentanaSeleccion extends StatelessWidget {
  final Pokemon pokemon;

  const VentanaSeleccion({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pokemon.name.toUpperCase())),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;

          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Columna izquierda con scroll vertical propio
                    SizedBox(
                      width: 320,
                      height: MediaQuery.of(context).size.height,
                      child: SingleChildScrollView(child: _leftColumn(context)),
                    ),
                    const SizedBox(width: 16),
                    // Columna derecha con scroll vertical propio
                    Expanded(
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height,
                        child: SingleChildScrollView(
                          child: _rightColumn(context),
                        ),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _leftColumn(context),
                      const SizedBox(height: 16),
                      _rightColumn(context),
                    ],
                  ),
                );
        },
      ),
    );
  }

  Widget _leftColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: Image.network(
            pokemon.imagenPokemon,
            width: 300,
            height: 300,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Column(
                children: const [
                  Icon(Icons.broken_image),
                  SizedBox(height: 4),
                  Text('Error cargando imagen'),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        if ((pokemon.sonido ?? '').isNotEmpty)
          PlayCryButtonCached(url: pokemon.sonido)
        else
          const Text(
            'Sin sonido disponible',
            style: TextStyle(fontFamily: 'Courier'),
          ),
        const SizedBox(height: 20),
        const SizedBox(height: 20),
        Text(
          pokemon.name.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Courier',
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Pokedex: ${pokemon.id}',
          style: const TextStyle(
            fontFamily: 'Courier',
            fontSize: 22,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Estadísticas:',
          style: TextStyle(
            fontFamily: 'Courier',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: RadarStats(
            stats: [
              pokemon.stats.hp,
              pokemon.stats.attack,
              pokemon.stats.defense,
              pokemon.stats.specialAttack,
              pokemon.stats.specialDefense,
              pokemon.stats.speed,
            ],
            labels: const ["HP", "ATQ", "DEF", "ATQ ESP", "DEF ESP", "VEL"],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              "Altura: ${pokemon.height / 10} m",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 16),
            Text(
              "Peso: ${pokemon.peso / 10} kg",
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }

  Widget _rightColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Tipos"),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: pokemon.tipo.map((t) {
            Color color = switch (t.toLowerCase()) {
              "fire" => Colors.red,
              "water" => Colors.blue,
              "grass" => Colors.green,
              "electric" => Colors.yellow,
              "poison" => Colors.purple,
              "rock" => Colors.brown,
              _ => Colors.grey,
            };
            return Chip(
              label: Text(
                t.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'Courier',
                  color: Colors.white,
                ),
              ),
              backgroundColor: color,
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _buildSectionTitle("Habilidades"),
        const SizedBox(height: 8),
        FutureBuilder(
          future: fetchAbilityDescriptions(pokemon),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return DataTable(
                columns: const [
                  DataColumn(label: Text('Nombre')),
                  DataColumn(label: Text('Descripción')),
                ],
                rows: pokemon.abilities
                    .map(
                      (ability) => DataRow(
                        cells: [
                          DataCell(Text(ability.name.toUpperCase())),
                          DataCell(
                            SizedBox(
                              width: 800,
                              height: 500,
                              child: SingleChildScrollView(
                                child: Text(
                                  ability.description ?? 'No disponible',
                                  softWrap: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              );
            }
          },
        ),
        const SizedBox(height: 16),
        _buildSectionTitle("Descripción"),
        const SizedBox(height: 8),
        FutureBuilder(
          future: pokemon.description != null
              ? Future.value(pokemon.description)
              : fetchPokemonDescription(pokemon.speciesUrl),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else {
              pokemon.description = snapshot.data as String?;
              return Text(
                pokemon.description ?? 'Descripción no disponible',
                style: const TextStyle(fontSize: 16),
              );
            }
          },
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.group_add),
            label: const Text('Agregar al equipo'),
            onPressed: () {
              final added = TeamService.instance.entrenador.equipo.add(pokemon);
              final messenger = ScaffoldMessenger.of(context);
              if (added) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Pokémon agregado al equipo')),
                );
              } else {
                final len =
                    TeamService.instance.entrenador.equipo.pokemons.length;
                final message =
                    len >= TeamService.instance.entrenador.equipo.maxPokemons
                    ? 'No se puede agregar: equipo lleno (6)'
                    : 'Este Pokémon ya está en el equipo';
                messenger.showSnackBar(SnackBar(content: Text(message)));
              }
            },
          ),
        ),
        const SizedBox(height: 35),
        _buildSectionTitle("Linea Evolutiva"),
        const SizedBox(height: 25),
        FutureBuilder<Map<String, dynamic>>(
          future: fetchEvolutionChain(pokemon.speciesUrl), // llama a la api
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return const Text("Error al cargar la evolución.");
            } else if (!snapshot.hasData ||
                (snapshot.data!["names"] as List).isEmpty) {
              return const Text("Sin linea evolutiva.");
            } else {
              final Map<String, dynamic> data = snapshot.data!;
              final List<String> names = data["names"] as List<String>;
              final List<Evolutiondetails> details =
                  data["details"] as List<Evolutiondetails>;
              return _buildEvolutionRow(context, names, details);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: TextStyles.titleText);
  }
}

Widget _buildEvolutionRow(
  BuildContext context,
  List<String> names,
  List<Evolutiondetails> details,
) {
  List<Widget> evolutionWidgets = [];

  for (int i = 0; i < names.length; i++) {
    final name = names[i];

    // tarjeta del Pokémon
    evolutionWidgets.add(
      FutureBuilder<Pokemon?>(
        future: _fetchPokemonData(name),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: SizedBox(
                width: 100,
                height: 130,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            );
          }

          // Si hay error o datos nulos, mostramos el nombre del pokemon para no romper el layout
          if (!snapshot.hasData || snapshot.data == null) {
            return SizedBox(
              width: 100,
              child: Text(name, style: const TextStyle(fontSize: 14)),
            );
          }

          final evoPokemon = snapshot.data!;
          return GestureDetector(
            onTap: () {
              // navegación al pokemon clickeado
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  // ruta pokemon seleccionado
                  builder: (context) => VentanaSeleccion(pokemon: evoPokemon),
                ),
                (Route<dynamic> route) => route.isFirst,
              );
            },
            child: SizedBox(
              width: 100,
              child: Column(
                children: [
                  Image.network(
                    evoPokemon.imagenPokemon,
                    width: 80,
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  Text(
                    evoPokemon.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (i < names.length - 1) {
      final nextName = names[i + 1];
      final transitionDetail = details.firstWhere(
        (d) => d.evolvesFrom == name && d.evolvesTo == nextName,
        orElse: () => Evolutiondetails(
          evolvesFrom: name,
          evolvesTo: nextName,
          trigger: 'unknown',
          condition: 'Condición desconocida',
        ),
      );

      evolutionWidgets.add(_buildEvolutionArrow(transitionDetail));
    }
  }

  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: evolutionWidgets,
    ),
  );
}

Widget _buildEvolutionArrow(Evolutiondetails detail) {
  // Si se necesita un objeto, se carga su imagen
  Widget? itemWidget;
  if (detail.itemUrl != null) {
    itemWidget = FutureBuilder<String>(
      future: fetchItemImageUrl(detail.itemUrl!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting ||
            !snapshot.hasData) {
          return const SizedBox(width: 32, height: 32);
        }
        return Image.network(snapshot.data!, width: 32, height: 32);
      },
    );
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Condición o Imagen del Objeto
        itemWidget ??
            Text(
              detail.condition,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),

        // Flecha de evolución
        const Icon(Icons.arrow_right_alt, size: 40, color: Colors.grey),
      ],
    ),
  );
}

class RadarStats extends StatelessWidget {
  final List<int> stats; // Deben ser 6 valores
  final List<String> labels;
  final int maxStat;

  const RadarStats({
    super.key,
    required this.stats,
    required this.labels,
    this.maxStat = 200, // Ajusta según el máximo posible
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(220, 220),
      painter: _RadarPainter(stats, labels, maxStat),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<int> stats;
  final List<String> labels;
  final int maxStat;

  _RadarPainter(this.stats, this.labels, this.maxStat);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint borderPaint = Paint()
      ..color = Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final Paint fillPaint = Paint()
      ..color = Colors.blue.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final double r = size.width / 2 * 0.8;
    final Offset center = Offset(size.width / 2, size.height / 2);

    // Dibuja el hexágono base
    final Path border = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (pi / 2) + (2 * pi * i / 6);
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      if (i == 0) {
        border.moveTo(x, y);
      } else {
        border.lineTo(x, y);
      }
    }
    border.close();
    canvas.drawPath(border, borderPaint);

    // Dibuja el área de estadísticas
    final Path statsPath = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (pi / 2) + (2 * pi * i / 6);
      final value = 1.5 * (stats[i].clamp(0, maxStat) / maxStat);
      final x = center.dx + r * value * cos(angle);
      final y = center.dy + r * value * sin(angle);
      if (i == 0) {
        statsPath.moveTo(x, y);
      } else {
        statsPath.lineTo(x, y);
      }
    }
    statsPath.close();
    canvas.drawPath(statsPath, fillPaint);

    // Dibuja las etiquetas y los valores numéricos
    final textStyle = const TextStyle(
      color: Colors.black,
      fontSize: 14,
      fontFamily: 'Courier',
      fontWeight: FontWeight.bold,
    );
    final valueStyle = const TextStyle(
      color: Colors.black87,
      fontSize: 13,
      fontFamily: 'Courier',
    );

    for (int i = 0; i < 6; i++) {
      final angle = (pi / 2) + (2 * pi * i / 6);
      final x = center.dx + (r + 18) * cos(angle);
      final y = center.dy + (r + 18) * sin(angle);

      // Etiqueta
      final textSpan = TextSpan(text: labels[i], style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();

      // Valor numérico (debajo de la etiqueta)
      final valueSpan = TextSpan(text: stats[i].toString(), style: valueStyle);
      final valuePainter = TextPainter(
        text: valueSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      // Dibuja la etiqueta
      canvas.translate(x - textPainter.width / 2, y - textPainter.height / 2);
      textPainter.paint(canvas, Offset.zero);
      // Dibuja el número debajo
      canvas.translate(0, textPainter.height + 2);
      valuePainter.paint(canvas, Offset(0, 0));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PlayCryButtonCached extends StatefulWidget {
  final String? url;
  const PlayCryButtonCached({super.key, required this.url});

  @override
  State<PlayCryButtonCached> createState() => _PlayCryButtonCachedState();
}

class _PlayCryButtonCachedState extends State<PlayCryButtonCached> {
  late AudioPlayer _player;
  bool _isPlaying = false;
  bool _busy = false;
  String? _localPath;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    _player.onPlayerStateChanged.listen((s) {
      if (!mounted) return;
      setState(() => _isPlaying = s == PlayerState.playing);
    });
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
    });
  }

  Future<String?> _ensureLocal(String url) async {
    try {
      final dir = await getTemporaryDirectory();
      final fileName = url.split('/').last; // p.ej. 25.ogg
      final path = '${dir.path}/$fileName';
      final f = File(path);
      if (await f.exists() && await f.length() > 0) return path;

      final r = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200 && r.bodyBytes.isNotEmpty) {
        await f.writeAsBytes(r.bodyBytes, flush: true);
        return path;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _toggle() async {
    final url = (widget.url ?? '').trim();
    if (_busy || url.isEmpty) return;

    setState(() => _busy = true);
    try {
      if (_isPlaying) {
        await _player.stop();
        return;
      }
      _localPath ??= await _ensureLocal(url);
      if (_localPath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener el audio')),
        );
        return;
      }
      await _player.play(DeviceFileSource(_localPath!));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al reproducir: $e')));
      try {
        await _player.dispose();
      } catch (_) {}
      _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasUrl = (widget.url ?? '').isNotEmpty;
    return ElevatedButton.icon(
      onPressed: hasUrl && !_busy ? _toggle : null,
      icon: Icon(_isPlaying ? Icons.stop : Icons.volume_up),
      label: Text(
        _isPlaying ? 'Detener' : (_busy ? 'Cargando…' : 'Reproducir sonido'),
      ),
    );
  }
}
