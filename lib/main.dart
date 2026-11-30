import 'package:flutter/material.dart';
import 'lectura_screen.dart';

void main() {
  runApp(const SantaBibliaApp());
}

class SantaBibliaApp extends StatelessWidget {
  const SantaBibliaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Santa Biblia Cantera JR',
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF9A762F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9A762F),
        ),
        useMaterial3: true,
      ),
      home: const PortadaScreen(),
    );
  }
}

class PortadaScreen extends StatefulWidget {
  const PortadaScreen({super.key});

  @override
  State<PortadaScreen> createState() => _PortadaScreenState();
}

class _PortadaScreenState extends State<PortadaScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LecturaScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset(
          'assets/imagenes/portada_cantera_jr.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Text(
                'No se pudo cargar la portada.',
                textAlign: TextAlign.center,
              ),
            );
          },
        ),
      ),
    );
  }
}
