
import 'dart:convert';
import 'package:flutter/services.dart';

class EntradaDiccionario {
  final String palabra;
  final String letrasOriginales;
  final String idioma;
  final String transliteracion;
  final String significado;
  final String contextoHistorico;
  final String contextoEspiritual;
  final List<String> referencias;

  EntradaDiccionario({
    required this.palabra,
    required this.letrasOriginales,
    required this.idioma,
    required this.transliteracion,
    required this.significado,
    required this.contextoHistorico,
    required this.contextoEspiritual,
    required this.referencias,
  });

  factory EntradaDiccionario.fromJson(Map<String, dynamic> json) {
    return EntradaDiccionario(
      palabra: json['palabra'] ?? '',
      letrasOriginales: json['letrasOriginales'] ?? '',
      idioma: json['idioma'] ?? '',
      transliteracion: json['transliteracion'] ?? '',
      significado: json['significado'] ?? '',
      contextoHistorico: json['contextoHistorico'] ?? '',
      contextoEspiritual: json['contextoEspiritual'] ?? '',
      referencias: List<String>.from(json['referencias'] ?? []),
    );
  }
}

class DiccionarioService {
  static Future<List<EntradaDiccionario>> cargar() async {
    final contenido = await rootBundle.loadString(
      'assets/diccionario/diccionario.json',
    );

    final List<dynamic> datos = jsonDecode(contenido);

    final entradas = datos.map((item) {
      return EntradaDiccionario.fromJson(item);
    }).toList();

    entradas.sort((a, b) =>
        a.palabra.toLowerCase().compareTo(b.palabra.toLowerCase()));

    return entradas;
  }
}
