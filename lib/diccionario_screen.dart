import 'package:flutter/material.dart';
import 'diccionario_service.dart';

const Color dicVerde = Color(0xFF073B2B);
const Color dicDorado = Color(0xFFD6AD55);
const Color dicPergamino = Color(0xFFF5E8C9);

class DiccionarioScreen extends StatefulWidget {
  const DiccionarioScreen({super.key});

  @override
  State<DiccionarioScreen> createState() =>
      _DiccionarioScreenState();
}

class _DiccionarioScreenState extends State<DiccionarioScreen> {
  late Future<List<EntradaDiccionario>> futuro;
  final TextEditingController buscar = TextEditingController();

  @override
  void initState() {
    super.initState();
    futuro = DiccionarioService.cargar();
  }

  @override
  void dispose() {
    buscar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EntradaDiccionario>>(
      future: futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: dicVerde),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error al cargar el diccionario: ${snapshot.error}'),
          );
        }

        final entradas = snapshot.data ?? [];
        final consulta = buscar.text.trim().toLowerCase();

        final resultados = entradas.where((e) {
          return e.palabra.toLowerCase().contains(consulta) ||
              e.significado.toLowerCase().contains(consulta) ||
              e.contextoHistorico.toLowerCase().contains(consulta) ||
              e.contextoEspiritual.toLowerCase().contains(consulta) ||
              e.referencias.join(' ').toLowerCase().contains(consulta);
        }).toList();

        return Container(
          color: dicPergamino,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: dicVerde,
                  border: Border(
                    bottom: BorderSide(
                      color: dicDorado,
                      width: 2,
                    ),
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      color: dicDorado,
                      size: 42,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'DICCIONARIO BÍBLICO',
                      style: TextStyle(
                        color: dicDorado,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Hebreo • Griego • Español',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: TextField(
                  controller: buscar,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Buscar una palabra bíblica...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: dicVerde,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        buscar.clear();
                        setState(() {});
                      },
                    ),
                    filled: true,
                    fillColor: const Color(0xFFFFF8E9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: dicDorado),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${resultados.length} palabras encontradas',
                  style: const TextStyle(
                    color: dicVerde,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Expanded(
                child: resultados.isEmpty
                    ? const Center(
                        child: Text('No se encontraron palabras.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                        itemCount: resultados.length,
                        itemBuilder: (context, index) {
                          final entrada = resultados[index];

                          return Card(
                            color: const Color(0xFFFFF8E9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                              side: const BorderSide(
                                color: dicDorado,
                              ),
                            ),
                            child: ListTile(
                              title: Text(
                                entrada.palabra,
                                style: const TextStyle(
                                  color: dicVerde,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                entrada.significado,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                color: dicDorado,
                                size: 17,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetalleDiccionario(
                                      entrada: entrada,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DetalleDiccionario extends StatelessWidget {
  final EntradaDiccionario entrada;

  const DetalleDiccionario({
    super.key,
    required this.entrada,
  });

  Widget seccion(String titulo, String contenido) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: dicVerde,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            contenido.isEmpty ? 'Información no disponible.' : contenido,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dicPergamino,
      appBar: AppBar(
        backgroundColor: dicVerde,
        foregroundColor: dicDorado,
        title: const Text('Estudio bíblico'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            entrada.palabra,
            style: const TextStyle(
              color: dicVerde,
              fontSize: 29,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${entrada.idioma} • ${entrada.transliteracion}',
            style: const TextStyle(
              color: dicVerde,
              fontSize: 16,
            ),
          ),
          if (entrada.letrasOriginales.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              entrada.letrasOriginales,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontSize: 30,
                color: dicVerde,
              ),
            ),
          ],
          const Divider(color: dicDorado, height: 30),
          seccion('Significado', entrada.significado),
          seccion('Contexto histórico', entrada.contextoHistorico),
          seccion('Contexto espiritual', entrada.contextoEspiritual),
          seccion(
            'Referencias bíblicas',
            entrada.referencias.join('\n'),
          ),
        ],
      ),
    );
  }
}
