import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// Insignia del AppBar con el número de visitas.
///
/// Es Stateless: no guarda el número, solo lo escucha. El dato vive en
/// CafeScreen (ancestro común de las tarjetas y del AppBar), pero gracias a
/// ValueListenableBuilder solo esta insignia se reconstruye cuando cambia.
class ContadorVisitas extends StatelessWidget {
  final ValueListenable<int> visitas;

  const ContadorVisitas({super.key, required this.visitas});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: visitas,
      // child no depende del número: se construye una sola vez.
      child: const Icon(Icons.place_outlined),
      builder: (context, total, icono) =>
          Badge(label: Text('$total'), child: icono),
    );
  }
}
