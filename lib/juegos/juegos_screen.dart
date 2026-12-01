import 'sopa_letras_screen.dart';
import 'package:flutter/material.dart';

const Color juegoVerde = Color(0xFF073B2B);
const Color juegoOscuro = Color(0xFF05291F);
const Color juegoDorado = Color(0xFFD6AD55);
const Color juegoPergamino = Color(0xFFF5E8C9);

class JuegosScreen extends StatefulWidget {
  const JuegosScreen({super.key});

  @override
  State<JuegosScreen> createState() => _JuegosScreenState();
}

class _JuegosScreenState extends State<JuegosScreen> {
  int puntos = 0;
  int nivel = 1;

  final List<Map<String, dynamic>> juegos = [
    {'nombre': 'Trivia bíblica', 'icono': Icons.quiz, 'id': 0},
    {'nombre': 'Sopa de letras', 'icono': Icons.grid_on, 'id': 1},
    {'nombre': 'Completa el versículo', 'icono': Icons.menu_book, 'id': 2},
    {'nombre': 'Adivina el personaje', 'icono': Icons.person_search, 'id': 3},
    {'nombre': 'Memoria bíblica', 'icono': Icons.psychology, 'id': 4},
    {'nombre': 'Ordena la historia', 'icono': Icons.history_edu, 'id': 5},
    {'nombre': 'Batalla bíblica', 'icono': Icons.military_tech, 'id': 6},
  ];

  String get nombreNivel {
    if (nivel >= 5) return 'Experto de las Escrituras';
    if (nivel >= 4) return 'Maestro bíblico';
    if (nivel >= 3) return 'Conocedor';
    if (nivel >= 2) return 'Aprendiz';
    return 'Principiante';
  }

  void sumarPuntos(int cantidad) {
    setState(() {
      puntos += cantidad;
      nivel = (puntos ~/ 500) + 1;
      if (nivel > 5) nivel = 5;
    });
  }

void abrirJuego(int id) {
  if (id == 0) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TriviaBiblicaScreen(
          alGanar: sumarPuntos,
        ),
      ),
    );
    return;
  }

  if (id == 1) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SopaLetrasScreen(
          alGanar: sumarPuntos,
        ),
      ),
    );
    return;
  }

  final nombres = [
    'Trivia bíblica',
    'Sopa de letras',
    'Completa el versículo',
    'Adivina el personaje',
    'Memoria bíblica',
    'Ordena la historia',
    'Batalla bíblica',
  ];

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        '${nombres[id]} estará disponible próximamente.',
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Container(
      color: juegoPergamino,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [juegoVerde, juegoOscuro],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: juegoDorado, width: 2),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: juegoDorado,
                  size: 58,
                ),
                const SizedBox(height: 8),
                const Text(
                  'JUEGOS BÍBLICOS JR',
                  style: TextStyle(
                    color: juegoDorado,
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  '¡Aprende, juega y demuestra cuánto conoces la Palabra!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _dato(Icons.star, '$puntos', 'Puntos'),
                    _dato(Icons.military_tech, '$nivel', 'Nivel'),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  nombreNivel,
                  style: const TextStyle(
                    color: juegoDorado,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'ELIGE TU JUEGO',
            style: TextStyle(
              color: juegoVerde,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: juegos.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.12,
            ),
            itemBuilder: (context, index) {
              final juego = juegos[index];
              return InkWell(
                onTap: () => abrirJuego(juego['id']),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: juegoDorado,
                      width: 1.7,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        juego['icono'],
                        size: 43,
                        color: juegoVerde,
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Text(
                          juego['nombre'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: juegoVerde,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: juegoVerde,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: juegoDorado),
            ),
            child: const Column(
              children: [
                Icon(Icons.workspace_premium,
                    color: juegoDorado, size: 35),
                SizedBox(height: 5),
                Text(
                  'TUS PREMIOS',
                  style: TextStyle(
                    color: juegoDorado,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Bronce: 500 puntos\n'
                  'Plata: 1,500 puntos\n'
                  'Oro: 3,000 puntos\n'
                  'Corona bíblica: 5,000 puntos',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dato(IconData icono, String valor, String etiqueta) {
    return Column(
      children: [
        Icon(icono, color: juegoDorado, size: 27),
        Text(
          valor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          etiqueta,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }
}

class TriviaBiblicaScreen extends StatefulWidget {
  final Function(int) alGanar;

  const TriviaBiblicaScreen({
    super.key,
    required this.alGanar,
  });

  @override
  State<TriviaBiblicaScreen> createState() =>
      _TriviaBiblicaScreenState();
}

class _TriviaBiblicaScreenState extends State<TriviaBiblicaScreen> {
  int preguntaActual = 0;
  int aciertos = 0;
  int? seleccionada;
  bool respondida = false;
  bool terminado = false;

  final List<Map<String, dynamic>> preguntas = [
    {
      'pregunta': '¿Quién construyó el arca?',
      'opciones': ['Abraham', 'Noé', 'Moisés', 'David'],
      'correcta': 1,
    },
    {
      'pregunta': '¿Quién venció al gigante Goliat?',
      'opciones': ['David', 'Salomón', 'Josué', 'Samuel'],
      'correcta': 0,
    },
    {
      'pregunta': '¿En qué ciudad nació Jesús?',
      'opciones': ['Jerusalén', 'Nazaret', 'Belén', 'Jericó'],
      'correcta': 2,
    },
    {
      'pregunta': '¿Quién fue tragado por un gran pez?',
      'opciones': ['Pedro', 'Jonás', 'Pablo', 'Elías'],
      'correcta': 1,
    },
    {
      'pregunta': '¿Cuántos discípulos escogió Jesús?',
      'opciones': ['7', '10', '12', '40'],
      'correcta': 2,
    },
  ];

  void responder(int opcion) {
    if (respondida) return;

    setState(() {
      seleccionada = opcion;
      respondida = true;

      if (opcion == preguntas[preguntaActual]['correcta']) {
        aciertos++;
      }
    });
  }

  void siguiente() {
    if (preguntaActual < preguntas.length - 1) {
      setState(() {
        preguntaActual++;
        seleccionada = null;
        respondida = false;
      });
    } else {
      setState(() {
        terminado = true;
      });

      final recompensa = aciertos * 10;
      widget.alGanar(recompensa);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (terminado) {
      return Scaffold(
        backgroundColor: juegoPergamino,
        appBar: AppBar(
          title: const Text('Resultado de la trivia'),
          backgroundColor: juegoVerde,
          foregroundColor: juegoDorado,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events,
                  size: 85,
                  color: juegoDorado,
                ),
                const Text(
                  '¡JUEGO TERMINADO!',
                  style: TextStyle(
                    color: juegoVerde,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  'Respuestas correctas: $aciertos de ${preguntas.length}',
                  style: const TextStyle(fontSize: 18),
                ),
                Text(
                  'Ganaste ${aciertos * 10} puntos',
                  style: const TextStyle(
                    color: juegoVerde,
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('VOLVER A LOS JUEGOS'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pregunta = preguntas[preguntaActual];

    return Scaffold(
      backgroundColor: juegoPergamino,
      appBar: AppBar(
        title: const Text('Trivia bíblica'),
        backgroundColor: juegoVerde,
        foregroundColor: juegoDorado,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pregunta ${preguntaActual + 1} de ${preguntas.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: juegoVerde,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: (preguntaActual + 1) / preguntas.length,
              color: juegoDorado,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 35),
            Text(
              pregunta['pregunta'],
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: juegoVerde,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            ...(pregunta['opciones'] as List<String>)
                .asMap()
                .entries
                .map((entrada) {
              final esCorrecta =
                  entrada.key == pregunta['correcta'];
              final esSeleccionada =
                  entrada.key == seleccionada;

              Color fondo = Colors.white;
              if (respondida && esCorrecta) {
                fondo = Colors.green.shade200;
              } else if (respondida && esSeleccionada) {
                fondo = Colors.red.shade200;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  onPressed: () => responder(entrada.key),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: fondo,
                    foregroundColor: juegoVerde,
                    padding: const EdgeInsets.all(16),
                    side: const BorderSide(color: juegoDorado),
                  ),
                  child: Text(
                    entrada.value,
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
              );
            }),
            const Spacer(),
            if (respondida)
              ElevatedButton(
                onPressed: siguiente,
                style: ElevatedButton.styleFrom(
                  backgroundColor: juegoVerde,
                  foregroundColor: juegoDorado,
                  padding: const EdgeInsets.all(16),
                ),
                child: Text(
                  preguntaActual == preguntas.length - 1
                      ? 'VER RESULTADO'
                      : 'SIGUIENTE PREGUNTA',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

