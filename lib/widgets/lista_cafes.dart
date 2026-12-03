import 'package:flutter/material.dart';

import '../models/cafe_model.dart';
import '../utils/cafe_helpers.dart';
import 'cabecera_resumen.dart';
import 'estados_vista.dart';
import 'tarjeta_cafe.dart';

/// Lista de cafés con su cabecera de filtros.
///
/// Es Stateful porque es dueña de los filtros (_soloWifi, _soloMejores):
/// los usan la cabecera (valor de los switches), la lista (qué se muestra)
/// y el estado vacío (quitar filtros). Este widget es el ancestro común de
/// los tres, así que el estado vive aquí y no en toda la pantalla.
class ListaCafes extends StatefulWidget {
  final List<CafeModel> cafes;
  final bool usandoRespaldo;
  final Future<void> Function() onRefrescar;
  final ValueChanged<CafeModel> onVisitar;

  const ListaCafes({
    super.key,
    required this.cafes,
    required this.usandoRespaldo,
    required this.onRefrescar,
    required this.onVisitar,
  });

  @override
  State<ListaCafes> createState() => _ListaCafesState();
}

class _ListaCafesState extends State<ListaCafes> {
  bool _soloWifi = false;
  bool _soloMejores = false;

  // El resumen solo depende de la lista que llega del padre: se calcula
  // al crear el State y cuando el padre entrega una lista nueva, no en
  // cada build (por ejemplo, al mover un switch).
  late (double, int) _resumen;

  @override
  void initState() {
    super.initState();
    _resumen = resumen(widget.cafes);
  }

  @override
  void didUpdateWidget(covariant ListaCafes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.cafes, widget.cafes)) {
      _resumen = resumen(widget.cafes);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Los dos filtros se combinan: una cafetería debe cumplir ambos.
    final visibles = widget.cafes
        .where((c) => !_soloWifi || c.tieneWifi)
        .where((c) => !_soloMejores || c.mejorCalificada)
        .toList();
    final (promedio, conWifi) = _resumen;

    // Lo que va antes de las tarjetas. Todo está dentro de la misma lista
    // para que haga scroll junto (sin desborde con letra grande).
    final encabezado = <Widget>[
      if (widget.usandoRespaldo) const AvisoRespaldo(),
      CabeceraResumen(
        total: widget.cafes.length,
        promedio: promedio,
        conWifi: conWifi,
        soloWifi: _soloWifi,
        onCambiarWifi: (valor) => setState(() => _soloWifi = valor),
        soloMejores: _soloMejores,
        onCambiarMejores: (valor) => setState(() => _soloMejores = valor),
      ),
      if (visibles.isEmpty)
        EstadoVacio(
          etiquetaAccion: 'Quitar filtros',
          onAccion: () => setState(() {
            _soloWifi = false;
            _soloMejores = false;
          }),
        ),
    ];

    return RefreshIndicator(
      onRefresh: widget.onRefrescar,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: encabezado.length + visibles.length,
        itemBuilder: (context, index) {
          if (index < encabezado.length) return encabezado[index];
          final cafe = visibles[index - encabezado.length];
          return TarjetaCafe(
            key: ValueKey(cafe.id),
            cafe: cafe,
            alVisitar: () => widget.onVisitar(cafe),
          );
        },
      ),
    );
  }
}
