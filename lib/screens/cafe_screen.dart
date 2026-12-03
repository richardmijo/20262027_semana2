import 'package:flutter/material.dart';
import 'package:semana2/models/cafe_model.dart';
import 'package:semana2/services/cafe_service.dart';
import 'package:semana2/widgets/contador_visitas.dart';
import 'package:semana2/widgets/estados_vista.dart';
import 'package:semana2/widgets/lista_cafes.dart';

/// Pantalla de cafés conectada a la API.
///
/// Sigue siendo Stateful por dos motivos:
/// 1. Es dueña de los recursos: el servicio (Dio) y el contador de visitas,
///    que se crean aquí y se liberan en dispose.
/// 2. Guarda el estado de la carga (_cargando, _error, _cafes), que decide
///    qué cuerpo mostrar y que también usa el botón "Recargar API".
/// Los filtros bajaron a ListaCafes y el número de visitas solo reconstruye
/// ContadorVisitas.
class CafeScreen extends StatefulWidget {
  /// Se puede pasar un servicio falso en las pruebas.
  final CafeService? servicio;

  const CafeScreen({super.key, this.servicio});

  @override
  State<CafeScreen> createState() => _CafeScreenState();
}

class _CafeScreenState extends State<CafeScreen> {
  late final CafeService _cafeService = widget.servicio ?? CafeService();

  /// Lo comparten las tarjetas (lo cambian) y el AppBar (lo muestra).
  final ValueNotifier<int> _visitas = ValueNotifier<int>(0);

  bool _cargando = true;
  String? _error;
  List<CafeModel> _cafes = const [];
  bool _usandoRespaldo = false;

  @override
  void initState() {
    super.initState();
    _cargarCafes();
  }

  @override
  void dispose() {
    _visitas.dispose();
    // Solo cerramos el servicio si lo creamos nosotros (no el de las pruebas).
    if (widget.servicio == null) _cafeService.cerrar();
    super.dispose();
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
        _usandoRespaldo = _cafeService.usandoRespaldo;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget cuerpo;
    if (_cargando) {
      cuerpo = const EstadoCargando();
    } else if (_error != null) {
      cuerpo = EstadoError(mensaje: _error!, onReintentar: _cargarCafes);
    } else {
      cuerpo = ListaCafes(
        cafes: _cafes,
        usandoRespaldo: _usandoRespaldo,
        onRefrescar: _cargarCafes,
        // Sin setState: el ValueNotifier avisa solo a ContadorVisitas.
        onVisitar: (_) => _visitas.value++,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cafes de Loja'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: ContadorVisitas(visitas: _visitas)),
          ),
        ],
      ),
      body: cuerpo,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _cargarCafes,
        label: const Text('Recargar API'),
        icon: const Icon(Icons.refresh),
      ),
    );
  }
}
