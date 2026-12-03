import 'package:flutter/material.dart';
import 'package:semana2/models/cafe_model.dart';
import 'package:semana2/services/cafe_service.dart';
import 'package:semana2/widgets/cabecera_resumen.dart';
import 'package:semana2/widgets/estados_vista.dart';
import 'package:semana2/widgets/tarjeta_cafe.dart';

import '../utils/cafe_helpers.dart';

class CafeScreen extends StatefulWidget {
  /// Se puede pasar un servicio falso en las pruebas.
  final CafeService? servicio;

  const CafeScreen({super.key, this.servicio});

  @override
  State<CafeScreen> createState() => _CafeScreenState();
}

class _CafeScreenState extends State<CafeScreen> {
  late final CafeService _cafeService = widget.servicio ?? CafeService();

  bool _cargando = true;
  String? _error;
  List<CafeModel> _cafes = [];

  // filtros
  bool _soloWifi = false;
  bool _soloMejores = false;
  int _visitas = 0;

  @override
  void initState() {
    super.initState();
    _cargarCafes();
  }

  Future<void> _cargarCafes() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final resultado = await _cafeService.obtenerCafes();
      if (!mounted) return;

      setState(() {
        _cafes = resultado;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Los dos filtros se combinan: una cafetería debe cumplir ambos.
    final visibles = _cafes
        .where((c) => !_soloWifi || c.tieneWifi)
        .where((c) => !_soloMejores || c.mejorCalificada)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Cafes de Loja'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Badge(
                label: Text('$_visitas'),
                child: Icon(Icons.place_outlined),
              ),
            ),
          ),
        ],
      ),
      body: _construirCuerpo(visibles),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _cargarCafes,
        label: Text('Recargar API'),
        icon: Icon(Icons.refresh),
      ),
    );
  }

  Widget _construirCabecera() {
    final (promedio, conWifi) = resumen(_cafes);
    return CabeceraResumen(
      total: _cafes.length,
      promedio: promedio,
      conWifi: conWifi,
      soloWifi: _soloWifi,
      onToogleWifi: (val) => setState(() => _soloWifi = val),
      soloMejores: _soloMejores,
      onToogleMejores: (val) => setState(() => _soloMejores = val),
    );
  }

  Widget _construirCuerpo(List<CafeModel> visibles) {
    // Estado 1: cargando
    if (_cargando) {
      return EstadoCargando();
    }
    // Estado 2: Error
    if (_error != null) {
      return EstadoError(
        mensaje: _error!.replaceFirst('Exception: ', ''),
        onReintentar: _cargarCafes,
      );
    }
    // Estado 3: Vacio (la cabecera sigue visible para poder cambiar filtros)
    if (visibles.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cargarCafes,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            if (_cafeService.usandoRespaldo) const AvisoRespaldo(),
            _construirCabecera(),
            EstadoVacio(
              etiquetaAccion: 'Quitar filtros',
              onAccion: () => setState(() {
                _soloWifi = false;
                _soloMejores = false;
              }),
            ),
          ],
        ),
      );
    }
    // Estado 4: los datos. La cabecera es el primer elemento de la lista
    // para que todo haga scroll junto (sin desborde con letra grande).
    final respaldo = _cafeService.usandoRespaldo;
    final extra = respaldo ? 2 : 1;
    return RefreshIndicator(
      onRefresh: _cargarCafes,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: visibles.length + extra,
        itemBuilder: (context, index) {
          if (respaldo && index == 0) return const AvisoRespaldo();
          if (index == extra - 1) return _construirCabecera();
          final cafe = visibles[index - extra];
          return TarjetaCafe(
            cafe: cafe,
            alVisitar: () {
              setState(() {
                _visitas++;
              });
            },
          );
        },
      ),
    );
  }
}
