import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/item_model.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('grocery.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        category TEXT,
        price REAL,
        stock INTEGER
      )
    ''');
  }

  Future<int> insertItem(Item item) async {
    final db = await instance.database;
    return await db.insert('items', item.toMap());
  }

  Future<List<Item>> getItems() async {
    final db = await instance.database;
    final result = await db.query('items');
    return result.map((e) => Item.fromMap(e)).toList();
  }

  Future<int> updateItem(Item item) async {
    final db = await instance.database;
    return await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await instance.database;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
  
  Future<void> insertPrebuiltItemsIfNeeded() async {
  final db = await instance.database;

  final result =
      await db.rawQuery('SELECT COUNT(*) as count FROM items');
  final count = Sqflite.firstIntValue(result) ?? 0;

  if (count > 0) return; // Already added

  final items = [
    {'name': 'Rice (அரிசி)', 'category': 'Rice', 'price': 0.0, 'stock': 0},
    {'name': 'Basmati Rice (பாஸ்மதி அரிசி)', 'category': 'Rice', 'price': 0.0, 'stock': 0},
    {'name': 'Boiled Rice (புழுங்கல் அரிசி)', 'category': 'Rice', 'price': 0.0, 'stock': 0},

    {'name': 'Sunflower Oil (சூரியகாந்தி எண்ணெய்)', 'category': 'Oil', 'price': 0.0, 'stock': 0},
    {'name': 'Groundnut Oil (கடலை எண்ணெய்)', 'category': 'Oil', 'price': 0.0, 'stock': 0},
    {'name': 'Gingelly Oil (நல்லெண்ணெய்)', 'category': 'Oil', 'price': 0.0, 'stock': 0},

    {'name': 'Toor Dal (துவரம் பருப்பு)', 'category': 'Pulses', 'price': 0.0, 'stock': 0},
    {'name': 'Urad Dal (உளுந்து)', 'category': 'Pulses', 'price': 0.0, 'stock': 0},

    {'name': 'Chilli Powder (மிளகாய் தூள்)', 'category': 'Spices', 'price': 0.0, 'stock': 0},
    {'name': 'Turmeric Powder (மஞ்சள் தூள்)', 'category': 'Spices', 'price': 0.0, 'stock': 0},

    {'name': 'Biscuit (பிஸ்கெட்)', 'category': 'Snacks', 'price': 0.0, 'stock': 0},
    {'name': 'Tea Powder (தேயிலை தூள்)', 'category': 'Beverages', 'price': 0.0, 'stock': 0},

    {'name': 'Milk (பால்)', 'category': 'Dairy', 'price': 0.0, 'stock': 0},
    {'name': 'Soap (சோப்பு)', 'category': 'Household', 'price': 0.0, 'stock': 0},
  ];

  for (final item in items) {
    await db.insert('items', item);
  }
}

}
