import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ranch.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5, // bump when schema changes
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // ---------------------------------------------------------------------------
  // CREATE TABLES
  // ---------------------------------------------------------------------------
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE calves (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tag TEXT,
        sex TEXT,
        breed TEXT,
        color TEXT,
        birth_date TEXT,
        birth_weight TEXT,
        dam TEXT,
        sire TEXT,
        notes TEXT,
        twin INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calf_id INTEGER,
        date TEXT,
        buyer TEXT,
        price TEXT,
        weight TEXT,
        unit TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE weaning (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calf_id INTEGER,
        date TEXT,
        weight TEXT,
        unit TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE treatments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calf_id INTEGER,
        date TEXT,
        treatment TEXT,
        dose TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE vaccinations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calf_id INTEGER,
        date TEXT,
        vaccine TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE death_loss (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calf_id INTEGER,
        date TEXT,
        cause TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calf_id INTEGER,
        date TEXT,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE group_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        calf_id INTEGER NOT NULL,
        FOREIGN KEY (group_id) REFERENCES groups(id),
        FOREIGN KEY (calf_id) REFERENCES calves(id)
      )
    ''');
  }

  // ---------------------------------------------------------------------------
  // UPGRADE DATABASE
  // ---------------------------------------------------------------------------
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    // Ensure unit columns exist for older installs
    if (oldVersion < 5) {
      await db.execute("ALTER TABLE sales ADD COLUMN unit TEXT");
      await db.execute("ALTER TABLE weaning ADD COLUMN unit TEXT");
    }
  }

  // ---------------------------------------------------------------------------
  // CALVES CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertCalf(Map<String, dynamic> calf) async {
    final db = await database;
    return await db.insert('calves', calf);
  }

  Future<List<Map<String, dynamic>>> getAllCalves() async {
    final db = await database;
    return await db.query('calves', orderBy: 'tag ASC');
  }

  Future<Map<String, dynamic>?> getCalf(int id) async {
    final db = await database;
    final result = await db.query('calves', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> updateCalf(int id, Map<String, dynamic> calf) async {
    final db = await database;
    return await db.update('calves', calf, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCalf(int id) async {
    final db = await database;
    return await db.delete('calves', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // SALES CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertSale(Map<String, dynamic> sale) async {
    final db = await database;
    return await db.insert('sales', sale);
  }

  Future<List<Map<String, dynamic>>> getSales(int calfId) async {
    final db = await database;
    return await db.query(
      'sales',
      where: 'calf_id = ?',
      whereArgs: [calfId],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllSales() async {
    final db = await database;
    return await db.query('sales', orderBy: 'id DESC');
  }

  Future<int> updateSale(int id, Map<String, dynamic> sale) async {
    final db = await database;
    return await db.update('sales', sale, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteSale(int id) async {
    final db = await database;
    return await db.delete('sales', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // WEANING CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertWeaning(Map<String, dynamic> weaning) async {
    final db = await database;
    return await db.insert('weaning', weaning);
  }

  Future<List<Map<String, dynamic>>> getWeaning(int calfId) async {
    final db = await database;
    return await db.query(
      'weaning',
      where: 'calf_id = ?',
      whereArgs: [calfId],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllWeaning() async {
    final db = await database;
    return await db.query('weaning', orderBy: 'id DESC');
  }

  Future<int> updateWeaning(int id, Map<String, dynamic> weaning) async {
    final db = await database;
    return await db.update('weaning', weaning, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteWeaning(int id) async {
    final db = await database;
    return await db.delete('weaning', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // TREATMENTS CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertTreatment(Map<String, dynamic> treatment) async {
    final db = await database;
    return await db.insert('treatments', treatment);
  }

  Future<List<Map<String, dynamic>>> getTreatments(int calfId) async {
    final db = await database;
    return await db.query(
      'treatments',
      where: 'calf_id = ?',
      whereArgs: [calfId],
      orderBy: 'id DESC',
    );
  }

  Future<int> deleteTreatment(int id) async {
    final db = await database;
    return await db.delete('treatments', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // VACCINATIONS CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertVaccination(Map<String, dynamic> vaccination) async {
    final db = await database;
    return await db.insert('vaccinations', vaccination);
  }

  Future<List<Map<String, dynamic>>> getVaccinations(int calfId) async {
    final db = await database;
    return await db.query(
      'vaccinations',
      where: 'calf_id = ?',
      whereArgs: [calfId],
      orderBy: 'id DESC',
    );
  }

  Future<int> deleteVaccination(int id) async {
    final db = await database;
    return await db.delete('vaccinations', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // DEATH LOSS CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertDeathLoss(Map<String, dynamic> loss) async {
    final db = await database;
    return await db.insert('death_loss', loss);
  }

  Future<List<Map<String, dynamic>>> getDeathLoss(int calfId) async {
    final db = await database;
    return await db.query(
      'death_loss',
      where: 'calf_id = ?',
      whereArgs: [calfId],
      orderBy: 'id DESC',
    );
  }

  // ---------------------------------------------------------------------------
  // NOTES CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert('notes', note);
  }

  Future<List<Map<String, dynamic>>> getNotes(int calfId) async {
    final db = await database;
    return await db.query(
      'notes',
      where: 'calf_id = ?',
      whereArgs: [calfId],
      orderBy: 'id DESC',
    );
  }

  // ---------------------------------------------------------------------------
  // GROUPS CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertGroup(Map<String, dynamic> group) async {
    final db = await database;
    return await db.insert('groups', group);
  }

  Future<List<Map<String, dynamic>>> getAllGroups() async {
    final db = await database;
    return await db.query('groups', orderBy: 'id DESC');
  }

  Future<int> deleteGroup(int id) async {
    final db = await database;
    return await db.delete('groups', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // GROUP MEMBERS CRUD
  // ---------------------------------------------------------------------------
  Future<int> insertGroupMember(Map<String, dynamic> member) async {
    final db = await database;
    return await db.insert('group_members', member);
  }

  Future<List<Map<String, dynamic>>> getGroupMembers(int groupId) async {
    final db = await database;
    return await db.query(
      'group_members',
      where: 'group_id = ?',
      whereArgs: [groupId],
    );
  }

  Future<int> deleteGroupMember(int id) async {
    final db = await database;
    return await db.delete('group_members', where: 'id = ?', whereArgs: [id]);
  }
}