
import 'package:flutter/material.dart';

class SopaLetrasScreen extends StatefulWidget {
  final Function(int) alGanar;

  const SopaLetrasScreen({
    super.key,
    required this.alGanar,
  });

  @override
  State<SopaLetrasScreen> createState() =>
      _SopaLetrasScreenState();
}

class _SopaLetrasScreenState extends State<SopaLetrasScreen> {
  final Color verde = const Color(0xFF073B2B);
  final Color dorado = const Color(0xFFD6AD55);
  final Color pergamino = const Color(0xFFF5E8C9);

  final List<String> palabras = [
    'JESUS',
    'MOISES',
    'DAVID',
    'PEDRO',
    'PABLO',
  ];

  final List<String> letras = [
    'J','E','S','U','S','X',
    'M','O','I','S','E','S',
    'D','A','V','I','D','X',
    'P','E','D','R','O','X',
    'P','A','B','L','O','X',
    'X','C','R','U','Z','A',
  ];

  final Set<String> encontradas = {};
  final Set<int> seleccionadas = {};

  bool resultadoMostrado = false;

  void seleccionarLetra(int indice) {
    if (resultadoMostrado) return;

    setState(() {
      if (seleccionadas.contains(indice)) {
        seleccionadas.remove(indice);
      } else {
        seleccionadas.add(indice);
      }
    });

    comprobarPalabras();
  }

  void comprobarPalabras() {
    String? palabraEncontrada;
    List<int>? casillasEncontradas;

    for (int fila = 0; fila < 5; fila++) {
      final inicio = fila * 6;
      final casillas = List.generate(
        6,
        (i) => inicio + i,
      );

      final palabra = casillas
          .map((i) => letras[i])
          .join();

      if (palabras.contains(palabra) &&
          !encontradas.contains(palabra) &&
          casillas.every(seleccionadas.contains)) {
        palabraEncontrada = palabra;
        casillasEncontradas = casillas;
        break;
      }
    }

    if (palabraEncontrada != null) {
      setState(() {
        encontradas.add(palabraEncontrada!);
        seleccionadas.removeAll(casillasEncontradas!);
      });

      widget.alGanar(20);

      if (encontradas.length == palabras.length) {
        widget.alGanar(50);

        resultadoMostrado = true;

        Future.delayed(
          const Duration(milliseconds: 400),
          () {
            if (mounted) mostrarResultado();
          },
        );
      }
    }
  }

  void mostrarResultado() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            '¡Excelente trabajo!',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            '¡Encontraste todas las palabras bíblicas!\n\n'
            'Ganaste 150 puntos en total.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('CONTINUAR'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pergamino,
      appBar: AppBar(
        title: const Text('Sopa de letras bíblica'),
        backgroundColor: verde,
        foregroundColor: dorado,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'ENCUENTRA LAS PALABRAS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF073B2B),
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Palabras encontradas: '
            '${encontradas.length}/${palabras.length}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: letras.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
            ),
            itemBuilder: (context, index) {
              final activa = seleccionadas.contains(index);

              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => seleccionarLetra(index),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: activa ? dorado : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: verde),
                  ),
                  child: Text(
                    letras[index],
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: verde,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 25),

          const Text(
            'PALABRAS QUE DEBES ENCONTRAR',
            style: TextStyle(
              color: Color(0xFF073B2B),
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...palabras.map((palabra) {
            final encontrada = encontradas.contains(palabra);

            return ListTile(
              leading: Icon(
                encontrada
                    ? Icons.check_circle
                    : Icons.search,
                color: verde,
              ),
              title: Text(
                palabra,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: encontrada
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
              trailing: encontrada
                  ? const Icon(
                      Icons.stars,
                      color: Color(0xFFD6AD55),
                    )
                  : null,
            );
          }),

          const SizedBox(height: 15),

          const Text(
            'Cada palabra vale 20 puntos. '
            'Al completar el juego recibirás 50 puntos adicionales.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF173D2C),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
