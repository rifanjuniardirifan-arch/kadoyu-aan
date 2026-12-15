
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      'kadoyu.db',
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );

    return _database!;
  }

  // Membuat database baru
  Future<void> _createDatabase(Database db, int version) async {
    await _createTables(db);
    await _seedCategories(db);
    await _seedProducts(db);
  }

  // Upgrade database lama tanpa menghapus akun
  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createTables(db);
      await _seedCategories(db);
      await _seedProducts(db);
    }
  }

  Future<void> _createTables(Database db) async {
    // Tabel users dipertahankan
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        price INTEGER NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        category_id INTEGER NOT NULL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL UNIQUE,
        quantity INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'Diproses',
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER,
        product_name TEXT NOT NULL,
        price INTEGER NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');
  }

  // Seed kategori
  Future<void> _seedCategories(Database db) async {
    final categories = ['Gelang', 'Kalung', 'Cincin', 'Gantungan'];

    for (final category in categories) {
      await db.insert(
        'categories',
        {'name': category},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // Seed produk awal
  Future<void> _seedProducts(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM products'),
    );

    if ((count ?? 0) > 0) return;

    final sampleProducts = [
      {
        'name': 'Gelang Minimalis',
        'description': 'Gelang minimalis untuk penggunaan sehari-hari.',
        'price': 15000,
        'stock': 20,
        'category_id': 1,
      },
      {
        'name': 'Kalung Cantik',
        'description': 'Kalung dengan desain sederhana dan elegan.',
        'price': 25000,
        'stock': 15,
        'category_id': 2,
      },
      {
        'name': 'Cincin Fashion',
        'description': 'Cincin fashion untuk melengkapi penampilan.',
        'price': 20000,
        'stock': 12,
        'category_id': 3,
      },
      {
        'name': 'Gantungan Kunci',
        'description': 'Gantungan kunci lucu untuk tas dan kunci.',
        'price': 10000,
        'stock': 30,
        'category_id': 4,
      },
    ];

    for (final product in sampleProducts) {
      await db.insert('products', product);
    }
  }

  // ================= USERS =================

  Future<int> registerUser(
    String nama,
    String email,
    String password,
  ) async {
    final db = await database;

    return db.insert(
      'users',
      {
        'nama': nama,
        'email': email.trim().toLowerCase(),
        'password': password,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<bool> loginUser(String email, String password) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );

    return result.isNotEmpty;
  }

  // ================= CATEGORIES =================

  Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return db.query('categories', orderBy: 'name ASC');
  }

  Future<int> addCategory(String name) async {
    final db = await database;
    return db.insert(
      'categories',
      {'name': name.trim()},
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateCategory(int id, String name) async {
    final db = await database;
    return db.update(
      'categories',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;

    final used = await db.query(
      'products',
      where: 'category_id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (used.isNotEmpty) {
      throw Exception('Kategori masih digunakan produk');
    }

    return db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= PRODUCTS =================

  Future<List<Map<String, dynamic>>> getProducts({
    String? search,
    int? categoryId,
  }) async {
    final db = await database;

    String where = '';
    final args = <dynamic>[];

    if (search != null && search.trim().isNotEmpty) {
      where = 'name LIKE ?';
      args.add('%${search.trim()}%');
    }

    if (categoryId != null) {
      where += where.isEmpty ? 'category_id = ?' : ' AND category_id = ?';
      args.add(categoryId);
    }

    return db.query(
      'products',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
    );
  }

  Future<int> addProduct({
    required String name,
    required String description,
    required int price,
    required int stock,
    required int categoryId,
  }) async {
    if (name.trim().isEmpty) {
      throw Exception('Nama produk wajib diisi');
    }
    if (price <= 0) throw Exception('Harga harus lebih dari 0');
    if (stock < 0) throw Exception('Stok tidak boleh negatif');

    final db = await database;

    return db.insert('products', {
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'stock': stock,
      'category_id': categoryId,
    });
  }

  Future<int> updateProduct({
    required int id,
    required String name,
    required String description,
    required int price,
    required int stock,
    required int categoryId,
  }) async {
    if (name.trim().isEmpty) {
      throw Exception('Nama produk wajib diisi');
    }
    if (price <= 0) throw Exception('Harga harus lebih dari 0');
    if (stock < 0) throw Exception('Stok tidak boleh negatif');

    final db = await database;

    return db.update(
      'products',
      {
        'name': name.trim(),
        'description': description.trim(),
        'price': price,
        'stock': stock,
        'category_id': categoryId,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;

    return db.transaction((txn) async {
      await txn.delete(
        'cart_items',
        where: 'product_id = ?',
        whereArgs: [id],
      );

      return txn.delete(
        'products',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ================= CART =================

  Future<void> addToCart(int productId, {int quantity = 1}) async {
    if (quantity < 1) throw Exception('Jumlah tidak valid');

    final db = await database;

    final product = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
    );

    if (product.isEmpty) throw Exception('Produk tidak ditemukan');

    final stock = product.first['stock'] as int;
    if (stock < quantity) throw Exception('Stok tidak mencukupi');

    final existing = await db.query(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [productId],
    );

    if (existing.isNotEmpty) {
      final oldQty = existing.first['quantity'] as int;
      final newQty = oldQty + quantity;

      if (newQty > stock) throw Exception('Melebihi stok tersedia');

      await db.update(
        'cart_items',
        {'quantity': newQty},
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    } else {
      await db.insert('cart_items', {
        'product_id': productId,
        'quantity': quantity,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;

    return db.rawQuery('''
      SELECT
        cart_items.id AS cart_id,
        products.id AS product_id,
        products.name,
        products.price,
        products.stock,
        cart_items.quantity,
        products.price * cart_items.quantity AS subtotal
      FROM cart_items
      INNER JOIN products ON products.id = cart_items.product_id
      ORDER BY cart_items.id DESC
    ''');
  }

  Future<int> updateCartQuantity(int productId, int quantity) async {
    if (quantity < 1) {
      return removeFromCart(productId);
    }

    final db = await database;

    final products = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [productId],
    );

    if (products.isEmpty) throw Exception('Produk tidak ditemukan');

    final stock = products.first['stock'] as int;
    if (quantity > stock) throw Exception('Stok tidak mencukupi');

    return db.update(
      'cart_items',
      {'quantity': quantity},
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<int> removeFromCart(int productId) async {
    final db = await database;
    return db.delete(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart_items');
  }

  // ================= CHECKOUT / ORDERS =================

  Future<int> checkout() async {
    final db = await database;

    return db.transaction((txn) async {
      final cartItems = await txn.rawQuery('''
        SELECT
          products.id AS product_id,
          products.name,
          products.price,
          products.stock,
          cart_items.quantity
        FROM cart_items
        INNER JOIN products ON products.id = cart_items.product_id
      ''');

      if (cartItems.isEmpty) {
        throw Exception('Keranjang masih kosong');
      }

      int total = 0;

      for (final item in cartItems) {
        final qty = item['quantity'] as int;
        final stock = item['stock'] as int;
        final price = item['price'] as int;

        if (qty > stock) {
          throw Exception('Stok ${item['name']} tidak mencukupi');
        }

        total += price * qty;
      }

      final orderId = await txn.insert('orders', {
        'total': total,
        'status': 'Diproses',
      });

      for (final item in cartItems) {
        final productId = item['product_id'] as int;
        final qty = item['quantity'] as int;
        final price = item['price'] as int;

        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': productId,
          'product_name': item['name'],
          'price': price,
          'quantity': qty,
        });

        await txn.update(
          'products',
          {'stock': (item['stock'] as int) - qty},
          where: 'id = ?',
          whereArgs: [productId],
        );
      }

      await txn.delete('cart_items');

      return orderId;
    });
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await database;
    return db.query('orders', orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> getOrderItems(int orderId) async {
    final db = await database;

    return db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }
}
