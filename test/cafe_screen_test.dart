import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:semana2/models/cafe_model.dart';
import 'package:semana2/screens/cafe_screen.dart';
import 'package:semana2/services/cafe_service.dart';
import 'package:semana2/widgets/tarjeta_cafe.dart';

/// Servicio falso: no usa internet.
class ServicioFalso extends CafeService {
  final List<CafeModel>? cafes;
  ServicioFalso(this.cafes);

  @override
  Future<List<CafeModel>> obtenerCafes() async {
    if (cafes == null) {
      throw Exception(
        'No hay conexión a internet. Revisa el modo avión o tu Wi-Fi.',
      );
    }
    return cafes!;
  }
}

/// Simula el JSON de la API: calificación y Wi-Fi salen del id.
CafeModel cafe(int id) => CafeModel.fromJson({
  'id': id,
  'title': 'Café número $id con un nombre bastante largo',
  'description': 'Descripción del café $id',
  'ingredients': ['Espresso', 'Leche vaporizada', 'Canela'],
});

Future<void> abrir(WidgetTester tester, List<CafeModel>? cafes) async {
  // Pantalla de iPhone (390 x 844) con la letra al máximo de accesibilidad.
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(3.2)),
        child: child!,
      ),
      home: CafeScreen(servicio: ServicioFalso(cafes)),
    ),
  );
  await tester.pumpAndSettle();
}

/// Hace scroll hasta el texto (con letra grande puede quedar fuera) y lo toca.
Future<void> tocar(WidgetTester tester, String texto) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

/// Recorre toda la lista (de arriba a abajo) y devuelve los ids mostrados.
/// También falla si en algún punto aparece un desborde (franja amarilla).
Future<Set<int>> idsVisibles(WidgetTester tester) async {
  final ids = <int>{};
  final lista = find.byType(Scrollable).first;
  final posicion = tester.state<ScrollableState>(lista).position;
  posicion.jumpTo(0);
  await tester.pumpAndSettle();
  while (true) {
    for (final t in tester.widgetList<TarjetaCafe>(find.byType(TarjetaCafe))) {
      ids.add(t.cafe.id);
    }
    expect(tester.takeException(), isNull);
    if (posicion.pixels >= posicion.maxScrollExtent) break;
    posicion.jumpTo(posicion.pixels + 300);
    await tester.pumpAndSettle();
  }
  return ids;
}

void main() {
  // ids 1,2,5,6,7 → calificaciones 4.1, 4.2, 4.5, 4.6, 4.7; Wi-Fi en pares.
  final lista = [1, 2, 5, 6, 7].map(cafe).toList();

  testWidgets('filtros combinados y letra grande sin desborde', (tester) async {
    await abrir(tester, lista);
    expect(await idsVisibles(tester), {1, 2, 5, 6, 7});
    expect(find.textContaining('Leche vaporizada'), findsWidgets);

    await tocar(tester, 'Mejor calificadas');
    expect(await idsVisibles(tester), {5, 6, 7});

    await tocar(tester, 'Solo con Wi-Fi');
    // Solo el 6 tiene Wi-Fi y 4,5 o más.
    expect(await idsVisibles(tester), {6});

    await tocar(tester, 'Mejor calificadas'); // quitar uno
    expect(await idsVisibles(tester), {2, 6});
  });

  testWidgets('estado vacío con los dos filtros', (tester) async {
    await abrir(tester, [1, 2, 5, 7].map(cafe).toList());
    await tocar(tester, 'Mejor calificadas');
    await tocar(tester, 'Solo con Wi-Fi');
    expect(await idsVisibles(tester), isEmpty);
    expect(find.text('No hay cafeterías que cumplan los filtros.'), findsOne);
    expect(tester.takeException(), isNull);

    // idsVisibles dejó la lista al final, donde está el botón.
    await tester.tap(find.text('Quitar filtros'));
    await tester.pumpAndSettle();
    expect(
      find.text('No hay cafeterías que cumplan los filtros.'),
      findsNothing,
    );
  });

  testWidgets('estado de error sin internet', (tester) async {
    await abrir(tester, null);
    expect(find.text('¡Ups! No pudimos obtener los cafes'), findsOne);
    expect(find.textContaining('modo avión'), findsOne);
    expect(find.text('Reintentar conexión'), findsOne);
    expect(tester.takeException(), isNull);
  });
}
