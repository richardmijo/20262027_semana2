import 'package:flutter/material.dart';

/// Resumen y filtros. Es Stateless: recibe los valores de los switches como
/// configuración y avisa los cambios al padre con callbacks (ValueChanged).
class CabeceraResumen extends StatelessWidget {
  final int total;
  final double promedio;
  final int conWifi;
  final bool soloWifi;
  final ValueChanged<bool> onCambiarWifi;
  final bool soloMejores;
  final ValueChanged<bool> onCambiarMejores;

  const CabeceraResumen({
    super.key,
    required this.total,
    required this.promedio,
    required this.conWifi,
    required this.soloWifi,
    required this.onCambiarWifi,
    required this.soloMejores,
    required this.onCambiarMejores,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    // Material (y no Container con color) para que los SwitchListTile
    // pinten bien su efecto al tocarlos.
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      child: Material(
        color: colores.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.coffee_rounded,
                    size: 36,
                    color: colores.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$total Cafeterias disponibles',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colores.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Calificacion promedio ${promedio.toStringAsFixed(1)} - $conWifi con Wi-Fi',
              ),
              const Divider(height: 20),
              // SwitchListTile hace que el texto ocupe el espacio libre y
              // salte de línea si no cabe (evita la franja amarilla).
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.wifi),
                title: const Text('Solo con Wi-Fi'),
                value: soloWifi,
                onChanged: onCambiarWifi,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.star_rounded),
                title: const Text('Mejor calificadas'),
                subtitle: const Text('4,5 o más'),
                value: soloMejores,
                onChanged: onCambiarMejores,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
