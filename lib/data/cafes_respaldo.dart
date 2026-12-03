/// Datos de respaldo con el MISMO formato que devuelve
/// https://api.sampleapis.com/coffee/hot (title, description, ingredients,
/// image, id). Se usan solo cuando el servidor responde con error (5xx),
/// para que la app se pueda probar aunque la API esté caída.
const List<Map<String, dynamic>> cafesRespaldo = [
  {
    'id': 1,
    'title': 'Black Coffee',
    'description': 'Café negro filtrado, sin leche ni azúcar.',
    'ingredients': ['Café'],
    'image': null,
  },
  {
    'id': 2,
    'title': 'Latte',
    'description':
        'Espresso con abundante leche vaporizada y un poco de espuma.',
    'ingredients': ['Espresso', 'Leche vaporizada'],
    'image': null,
  },
  {
    'id': 3,
    'title': 'Caramel Latte',
    'description': 'Latte endulzado con jarabe de caramelo.',
    'ingredients': ['Espresso', 'Leche vaporizada', 'Caramelo'],
    'image': null,
  },
  {
    'id': 4,
    'title': 'Cappuccino',
    'description': 'Partes iguales de espresso, leche y espuma de leche.',
    'ingredients': ['Espresso', 'Leche vaporizada', 'Espuma'],
    'image': null,
  },
  {
    'id': 5,
    'title': 'Americano',
    'description': 'Espresso diluido con agua caliente.',
    'ingredients': ['Espresso', 'Agua caliente'],
    'image': null,
  },
  {
    'id': 6,
    'title': 'Espresso',
    'description': 'Café corto y concentrado, base de casi todas las bebidas.',
    'ingredients': ['Espresso'],
    'image': null,
  },
  {
    'id': 7,
    'title': 'Macchiato',
    'description': 'Espresso "manchado" con un toque de espuma de leche.',
    'ingredients': ['Espresso', 'Espuma'],
    'image': null,
  },
  {
    'id': 8,
    'title': 'Mocha',
    'description': 'Espresso con chocolate y leche vaporizada.',
    'ingredients': ['Espresso', 'Chocolate', 'Leche vaporizada'],
    'image': null,
  },
  {
    'id': 9,
    'title': 'Hot Chocolate',
    'description': 'Chocolate caliente cremoso, sin café.',
    'ingredients': ['Chocolate', 'Leche vaporizada'],
    'image': null,
  },
  {
    'id': 10,
    'title': 'Café de Olla',
    'description': 'Café preparado con canela y panela, al estilo tradicional.',
    'ingredients': ['Café', 'Canela', 'Panela'],
    'image': null,
  },
];
