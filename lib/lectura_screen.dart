
import 'package:flutter/material.dart';
import 'biblia_service.dart';
import 'diccionario_screen.dart';
import 'package:flutter_tts/flutter_tts.dart';

const Color verde = Color(0xFF073B2B);
const Color verdeOscuro = Color(0xFF05291F);
const Color dorado = Color(0xFFD6AD55);
const Color pergamino = Color(0xFFF5E8C9);
const Color tinta = Color(0xFF173D2C);

class LecturaScreen extends StatefulWidget {
  const LecturaScreen({super.key});

  @override
  State<LecturaScreen> createState() => _LecturaScreenState();
}

class _LecturaScreenState extends State<LecturaScreen> {
  late Future<List<BibliaLibro>> futuroBiblia;

final FlutterTts lector = FlutterTts();

bool audioReproduciendo = false;
bool audioPausado = false;
String tipoVoz = 'masculina';

List<dynamic> vocesDisponibles = [];

  List<BibliaLibro> libros = [];
  BibliaLibro? libroSeleccionado;
  int? capituloSeleccionado;

  int paginaActual = 0;
  final Set<String> favoritos = {};
  final TextEditingController busquedaController =
      TextEditingController();

 @override
void initState() {
  super.initState();
  futuroBiblia = BibliaService.cargarBiblia();
  configurarAudio();
}

Future<void> configurarAudio() async {
  try {
    await lector.setLanguage('es-ES');
    await lector.setSpeechRate(0.42);
    await lector.setPitch(0.85);
    await lector.awaitSpeakCompletion(false);

    lector.setStartHandler(() {
      if (!mounted) return;
      setState(() {
        audioReproduciendo = true;
        audioPausado = false;
      });
    });

    lector.setCompletionHandler(() {
      if (!mounted) return;
      setState(() {
        audioReproduciendo = false;
        audioPausado = false;
      });
    });

    lector.setCancelHandler(() {
      if (!mounted) return;
      setState(() {
        audioReproduciendo = false;
        audioPausado = false;
      });
    });

    lector.setErrorHandler((mensaje) {
      debugPrint('Error de audio: $mensaje');
      if (!mounted) return;
      setState(() {
        audioReproduciendo = false;
        audioPausado = false;
      });
    });

    final voces = await lector.getVoices;

    if (mounted && voces != null) {
      setState(() {
        vocesDisponibles = List<dynamic>.from(voces);
      });
    }
  } catch (e) {
    debugPrint('Error al configurar el audio: $e');
  }
}

    await lector.setLanguage('es-ES');
    await lector.setSpeechRate(0.42);
    await lector.setPitch(0.85);

    final voces = await lector.getVoices;

    if (mounted && voces != null) {
      setState(() {
        vocesDisponibles = List<dynamic>.from(voces);
      });
    }
  } catch (e) {
    debugPrint('Error al configurar el audio: $e');
  }
}

  @override
void dispose() {
  lector.stop();
  busquedaController.dispose();
  super.dispose();
}

  String clave(BibliaLibro libro, int capitulo,
      BibliaVersiculo versiculo) {
    return '${libro.numero}-$capitulo-${versiculo.numero}';
  }
Future<void> reproducirCapitulo() async {
  if (libroSeleccionado == null || capituloSeleccionado == null) {
    return;
  }

  final versiculos =
      libroSeleccionado!.capitulos[capituloSeleccionado] ?? [];

  if (versiculos.isEmpty) return;

  final texto = versiculos
      .map((versiculo) => versiculo.texto)
      .join('. ');

  try {
    await lector.stop();
    await lector.speak(texto);

    if (mounted) {
      setState(() {
        audioReproduciendo = true;
        audioPausado = false;
      });
    }
  } catch (e) {
    debugPrint('Error al reproducir: $e');
  }
}

Future<void> pausarAudio() async {
  await lector.pause();

  if (mounted) {
    setState(() {
      audioPausado = true;
    });
  }
}

Future<void> detenerAudio() async {
  await lector.stop();

  if (mounted) {
    setState(() {
      audioReproduciendo = false;
      audioPausado = false;
    });
  }
}

Future<void> cambiarVoz(String voz) async {
  tipoVoz = voz;

  final vozElegida = voz == 'masculina' ? 'male' : 'female';

  try {
    final coincidencias = vocesDisponibles.where((v) {
      final nombre = v['name'].toString().toLowerCase();
      final genero = v['gender']?.toString().toLowerCase() ?? '';

      return genero == vozElegida ||
          nombre.contains(vozElegida);
    }).toList();

    if (coincidencias.isNotEmpty) {
      await lector.setVoice(
        Map<String, String>.from(coincidencias.first),
      );
    }

    if (mounted) setState(() {});
  } catch (e) {
    debugPrint('Error al cambiar la voz: $e');
  }
}

  void seleccionarLibro(BibliaLibro libro) {
    setState(() {
      libroSeleccionado = libro;
      capituloSeleccionado = libro.capitulos.isEmpty
          ? null
          : libro.capitulos.keys.first;
    });
  }

  void abrirBiblia() {
    setState(() {
      paginaActual = 1;
    });
  }

  void cambiarPagina(int pagina) {
    setState(() {
      paginaActual = pagina;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pergamino,
      body: FutureBuilder<List<BibliaLibro>>(
        future: futuroBiblia,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: verde),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No se pudo cargar la Biblia.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: tinta),
                ),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No se encontraron libros bíblicos.'),
            );
          }

          libros = snapshot.data!;

          return SafeArea(
            child: IndexedStack(
  index: paginaActual,
  children: [
    _pantallaInicio(),
    _pantallaBiblia(),
    _pantallaBuscar(),
    _pantallaGuardados(),
    const DiccionarioScreen(),
  ],
),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: paginaActual,
        onTap: cambiarPagina,
        type: BottomNavigationBarType.fixed,
        backgroundColor: verdeOscuro,
        selectedItemColor: dorado,
        unselectedItemColor: Colors.white70,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Biblia',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_rounded),
            label: 'Guardados',
          ),
BottomNavigationBarItem(
  icon: Icon(Icons.menu_book_outlined),
  label: 'Diccionario',
),
        ],
      ),
    );
  }

  Widget _pantallaInicio() {
    return Container(
      color: pergamino,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 28,
              horizontal: 18,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [verde, verdeOscuro],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: dorado, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: dorado,
                  size: 76,
                ),
                const SizedBox(height: 4),
                const Icon(
                  Icons.add,
                  color: dorado,
                  size: 34,
                ),
                const Text(
                  'SANTA BIBLIA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dorado,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const Text(
                  'CANTERA JR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: dorado,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: dorado,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'GRATIS',
                    style: TextStyle(
                      color: verdeOscuro,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'La Palabra de Dios',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Lee, estudia y guarda tus Escrituras favoritas',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              _estadistica(
                Icons.menu_book,
                '${libros.length}',
                'Libros',
              ),
              const SizedBox(width: 9),
              _estadistica(
                Icons.library_books,
                '2',
                'Testamentos',
              ),
              const SizedBox(width: 9),
              _estadistica(
                Icons.block,
                '0',
                'Anuncios',
              ),
            ],
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: verde,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: dorado, width: 2),
            ),
            child: const Text(
              'EXPLORA LA BIBLIA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: dorado,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _tarjetaTestamento(
                  'Antiguo',
                  'Testamento',
                  Icons.menu_book_rounded,
                  0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _tarjetaTestamento(
                  'Nuevo',
                  'Testamento',
                  Icons.auto_stories_rounded,
                  1,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          _botonPrincipal(
            'COMENZAR A LEER LA BIBLIA',
            Icons.auto_stories,
            abrirBiblia,
          ),

          const SizedBox(height: 15),

          const Text(
            'Santa Biblia Cantera JR',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tinta,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _estadistica(IconData icono, String numero, String titulo) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: verde,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: dorado, width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icono, color: dorado, size: 27),
            const SizedBox(height: 5),
            Text(
              numero,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaTestamento(
    String primera,
    String segunda,
    IconData icono,
    int testamento,
  ) {
    return InkWell(
      onTap: () {
        final inicio = testamento == 0 ? 0 : 39;
        final fin = testamento == 0 ? 39 : libros.length;

        if (inicio < libros.length) {
          seleccionarLibro(libros[inicio]);
          abrirBiblia();
        }
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 145,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4D9),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: dorado, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 45, color: verde),
            const SizedBox(height: 8),
            Text(
              '$primera\n$segunda',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: tinta,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonPrincipal(
    String texto,
    IconData icono,
    VoidCallback accion,
  ) {
    return ElevatedButton.icon(
      onPressed: accion,
      icon: Icon(icono, color: dorado),
      label: Text(
        texto,
        style: const TextStyle(
          color: dorado,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: verde,
        padding: const EdgeInsets.symmetric(vertical: 17),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: dorado),
        ),
      ),
    );
  }
Widget _controlesAudio() {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: verde,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: dorado, width: 1.5),
    ),
    child: Column(
      children: [
        const Text(
          'ESCUCHAR CAPÍTULO',
          style: TextStyle(
            color: dorado,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              tooltip: 'Reproducir',
              onPressed: reproducirCapitulo,
              icon: const Icon(
                Icons.play_circle_fill,
                color: dorado,
                size: 38,
              ),
            ),
            IconButton(
              tooltip: 'Pausar',
              onPressed: pausarAudio,
              icon: const Icon(
                Icons.pause_circle_filled,
                color: Colors.white,
                size: 38,
              ),
            ),
            IconButton(
              tooltip: 'Detener',
              onPressed: detenerAudio,
              icon: const Icon(
                Icons.stop_circle,
                color: Colors.redAccent,
                size: 38,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        DropdownButtonFormField<String>(
          value: tipoVoz,
          dropdownColor: const Color(0xFFFFF8E9),
          decoration: const InputDecoration(
            labelText: 'Seleccionar voz',
            filled: true,
            fillColor: Color(0xFFFFF8E9),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: 'masculina',
              child: Text('Voz masculina'),
            ),
            DropdownMenuItem(
              value: 'femenina',
              child: Text('Voz femenina'),
            ),
          ],
          onChanged: (voz) {
            if (voz != null) {
              cambiarVoz(voz);
            }
          },
        ),
      ],
    ),
  );
}

  Widget _pantallaBiblia() {
    return Container(
      color: pergamino,
      child: Column(
        children: [
          _encabezado('LECTURA BÍBLICA'),
          Padding(
            padding: const EdgeInsets.all(14),
            child: DropdownButtonFormField<int>(
              value: libroSeleccionado?.numero,
              decoration: _decoracion('Seleccionar libro'),
              items: libros.map((libro) {
                return DropdownMenuItem<int>(
                  value: libro.numero,
                  child: Text(libro.nombre),
                );
              }).toList(),
              onChanged: (numero) {
                if (numero != null) {
                  seleccionarLibro(
                    libros.firstWhere((l) => l.numero == numero),
                  );
                }
              },
            ),
          ),
          if (libroSeleccionado != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: DropdownButtonFormField<int>(
                value: capituloSeleccionado,
                decoration: _decoracion('Seleccionar capítulo'),
                items: libroSeleccionado!.capitulos.keys.map((capitulo) {
                  return DropdownMenuItem<int>(
                    value: capitulo,
                    child: Text('Capítulo $capitulo'),
                  );
                }).toList(),
                onChanged: (capitulo) {
                  setState(() {
                    capituloSeleccionado = capitulo;
                  });
                },
              ),
            ),
          const SizedBox(height: 12),

if (libroSeleccionado != null &&
    capituloSeleccionado != null)
  _controlesAudio(),

const SizedBox(height: 12),

          Expanded(
            child: libroSeleccionado == null
                ? const Center(
                    child: Text(
                      'Selecciona un libro para comenzar.',
                      style: TextStyle(color: tinta),
                    ),
                  )
                : _mostrarVersiculos(),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoracion(String etiqueta) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: const TextStyle(color: verde),
      filled: true,
      fillColor: const Color(0xFFFFF8E9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: dorado),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: dorado),
      ),
    );
  }

  Widget _encabezado(String titulo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: const BoxDecoration(
        color: verde,
        border: Border(
          bottom: BorderSide(color: dorado, width: 2),
        ),
      ),
      child: Text(
        titulo,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: dorado,
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _mostrarVersiculos() {
    final versiculos =
        libroSeleccionado!.capitulos[capituloSeleccionado] ?? [];

    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: versiculos.length,
      itemBuilder: (context, index) {
        final versiculo = versiculos[index];
        final id = clave(
          libroSeleccionado!,
          capituloSeleccionado!,
          versiculo,
        );
        final guardado = favoritos.contains(id);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: dorado.withOpacity(0.55),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 18,
                      height: 1.7,
                    ),
                    children: [
                      TextSpan(
                        text: '${versiculo.numero} ',
                        style: const TextStyle(
                          color: verde,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(text: versiculo.texto),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Guardar versículo',
                onPressed: () {
                  setState(() {
                    if (guardado) {
                      favoritos.remove(id);
                    } else {
                      favoritos.add(id);
                    }
                  });
                },
                icon: Icon(
                  guardado
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  color: verde,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pantallaBuscar() {
    final consulta = busquedaController.text.trim().toLowerCase();

    final resultados = <Map<String, dynamic>>[];

    if (consulta.isNotEmpty) {
      for (final libro in libros) {
        for (final entrada in libro.capitulos.entries) {
          for (final versiculo in entrada.value) {
            if (versiculo.texto.toLowerCase().contains(consulta)) {
              resultados.add({
                'libro': libro,
                'capitulo': entrada.key,
                'versiculo': versiculo,
              });
            }
          }
        }
      }
    }

    return Container(
      color: pergamino,
      child: Column(
        children: [
          _encabezado('BUSCAR EN LA BIBLIA'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: busquedaController,
              onChanged: (_) => setState(() {}),
              decoration: _decoracion('Escribe una palabra o frase').copyWith(
                prefixIcon: const Icon(Icons.search, color: verde),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: verde),
                  onPressed: () {
                    busquedaController.clear();
                    setState(() {});
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: consulta.isEmpty
                ? const Center(
                    child: Text(
                      'Escribe una palabra para buscar.',
                      style: TextStyle(color: tinta),
                    ),
                  )
                : resultados.isEmpty
                    ? const Center(
                        child: Text('No se encontraron resultados.'),
                      )
                    : ListView.builder(
                        itemCount: resultados.length,
                        itemBuilder: (context, index) {
                          final resultado = resultados[index];
                          final BibliaLibro libro = resultado['libro'];
                          final int capitulo = resultado['capitulo'];
                          final BibliaVersiculo versiculo =
                              resultado['versiculo'];

                          return ListTile(
                            title: Text(
                              '${libro.nombre} $capitulo:${versiculo.numero}',
                              style: const TextStyle(
                                color: verde,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(versiculo.texto),
                            onTap: () {
                              seleccionarLibro(libro);
                              setState(() {
                                capituloSeleccionado = capitulo;
                                paginaActual = 1;
                              });
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _pantallaGuardados() {
    final guardados = <Map<String, dynamic>>[];

    for (final libro in libros) {
      for (final entrada in libro.capitulos.entries) {
        for (final versiculo in entrada.value) {
          if (favoritos.contains(
            clave(libro, entrada.key, versiculo),
          )) {
            guardados.add({
              'libro': libro,
              'capitulo': entrada.key,
              'versiculo': versiculo,
            });
          }
        }
      }
    }

    return Container(
      color: pergamino,
      child: Column(
        children: [
          _encabezado('MIS VERSÍCULOS GUARDADOS'),
          Expanded(
            child: guardados.isEmpty
                ? const Center(
                    child: Text(
                      'Todavía no tienes versículos guardados.',
                      style: TextStyle(color: tinta),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: guardados.length,
                    itemBuilder: (context, index) {
                      final item = guardados[index];
                      final BibliaLibro libro = item['libro'];
                      final int capitulo = item['capitulo'];
                      final BibliaVersiculo versiculo =
                          item['versiculo'];

                      return Card(
                        color: const Color(0xFFFFF8E9),
                        child: ListTile(
                          title: Text(
                            '${libro.nombre} $capitulo:${versiculo.numero}',
                            style: const TextStyle(
                              color: verde,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(versiculo.texto),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: verde,
                            ),
                            onPressed: () {
                              setState(() {
                                favoritos.remove(
                                  clave(libro, capitulo, versiculo),
                                );
                              });
                            },
                          ),
                          onTap: () {
                            seleccionarLibro(libro);
                            setState(() {
                              capituloSeleccionado = capitulo;
                              paginaActual = 1;
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
