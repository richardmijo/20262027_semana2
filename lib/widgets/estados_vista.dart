import 'package:flutter/material.dart';

// Estado 1: Estado mientras DIO realiza la peticion
class EstadoCargando extends StatelessWidget {
  final String mensaje;

  const EstadoCargando({super.key, this.mensaje = 'Consultado API con DIO'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// Estado 2: mostrar errores
class EstadoError extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;

  const EstadoError({
    super.key,
    required this.mensaje,
    required this.onReintentar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 70, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              '¡Ups! No pudimos obtener los cafes',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: onReintentar,
              label: const Text('Reintentar conexión'),
              icon: const Icon(Icons.replay),
            ),
          ],
        ),
      ),
    );
  }
}

// Estado 3: Cuando no hay elementos
class EstadoVacio extends StatelessWidget {
  final String mensaje;
  final VoidCallback onAccion;
  final String etiquetaAccion;

  const EstadoVacio({
    super.key,
    this.mensaje = 'No hay cafeterías que cumplan los filtros.',
    required this.onAccion,
    this.etiquetaAccion = 'Quitar filtro de Wi-Fi',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.orange),
          const SizedBox(height: 12),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onAccion, child: Text(etiquetaAccion)),
        ],
      ),
    );
  }
}

// Aviso: el servidor falló y se están mostrando datos de respaldo
class AvisoRespaldo extends StatelessWidget {
  const AvisoRespaldo({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off, color: colores.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'El servidor no responde. Mostrando datos de respaldo.',
              style: TextStyle(color: colores.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
