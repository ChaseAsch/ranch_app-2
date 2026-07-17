import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

// Models
import '../models/animal.dart';
import '../models/animal_photo.dart';
import '../models/group.dart';
import '../models/vaccination.dart';
import '../models/treatment.dart';
import '../models/weaning.dart';
import '../models/sale.dart';
import '../models/brand_info.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final Directory docs = await getApplicationDocumentsDirectory();
    final String path = join(docs.path, 'ranch_ledger.db');

    return openDatabase(
      path,
      version: 10,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE animals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tag TEXT NOT NULL,
      tagColor TEXT,
      eid TEXT,
      species TEXT NOT NULL,
      sex TEXT NOT NULL,
      breed TEXT,
      birthDate TEXT,
      birthWeight REAL,
      dam TEXT,
      damColor TEXT,
      sire TEXT,
      sireColor TEXT,
      notes TEXT,
      photoPath TEXT
    );
  ''');

    await db.execute('''
    CREATE TABLE groups (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT
    );
  ''');

    await db.insert('groups', {
      'name': 'Breeding Group',
      'description': 'Animals used for breeding',
    });

    await db.insert('groups', {
      'name': 'Sold',
      'description': 'Animals that have been sold',
    });

    await db.insert('groups', {
      'name': 'Dead',
      'description': 'Animals that have died',
    });

    await db.execute('''
    CREATE TABLE animal_groups (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      group_id INTEGER NOT NULL,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE,
      FOREIGN KEY (group_id) REFERENCES groups(id) ON DELETE CASCADE
    );
  ''');

    await db.execute('''
    CREATE TABLE vaccinations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      date TEXT NOT NULL,
      vaccine TEXT NOT NULL,
      dose TEXT,
      booster_due TEXT,
      notes TEXT,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE
    );
  ''');

    await db.execute('''
    CREATE TABLE treatments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      date TEXT NOT NULL,
      treatment TEXT NOT NULL,
      medication TEXT,
      dosage TEXT,
      reason TEXT,
      notes TEXT,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE
    );
  ''');

    await db.execute('''
    CREATE TABLE weaning (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      date TEXT NOT NULL,
      weight TEXT,
      notes TEXT,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE
    );
  ''');

    await db.execute('''
    CREATE TABLE sales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      date TEXT NOT NULL,
      buyer TEXT,
      price REAL,
      weight REAL,
      notes TEXT,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE
    );
  ''');

    await db.execute('''
    CREATE TABLE brands (
  id INTEGER PRIMARY KEY AUTOINCREMENT,

  -- Brand Identity
  brand_image_path TEXT,
  brand_name TEXT,
  brand_registration TEXT,
  brand_location TEXT,
  brand_expiration TEXT,
  registration_state TEXT,

  -- Ownership
  owner_name TEXT,
  co_owners TEXT,

  -- Ranch Info
  ranch_name TEXT,
  mailing_address TEXT,
  ranch_address TEXT,
  city TEXT,
  state TEXT,
  zip TEXT,
  phone TEXT,
  email TEXT,

  -- Notes
  notes TEXT,

  -- Optional certificate image
  certificate_image_path TEXT
);
  ''');

    // Quick Actions
    await db.execute('''
    CREATE TABLE quick_actions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL,
      name TEXT NOT NULL,
      UNIQUE(type, name)
    );
  ''');

    await db.execute('''
    CREATE TABLE animal_photos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      file_path TEXT NOT NULL,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE
    );
  ''');

    // ⭐ Booster Reminders Table
    await db.execute('''
    CREATE TABLE booster_reminders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id INTEGER NOT NULL,
      vaccination_id INTEGER NOT NULL,
      due_date TEXT NOT NULL,
      completed INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE,
      FOREIGN KEY (vaccination_id) REFERENCES vaccinations(id) ON DELETE CASCADE
    );
  ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 10) {
      await db.execute('DROP TABLE IF EXISTS sale_paperwork');
      await db.delete('groups', where: 'name = ?', whereArgs: ['Active']);
    }

    // Ensure quick_actions exists
    if (oldVersion < 2) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS quick_actions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        name TEXT NOT NULL,
        UNIQUE(type, name)
      );
    ''');
    }

    // Add booster reminders if upgrading from older versions
    if (oldVersion < 11) {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS booster_reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        animal_id INTEGER NOT NULL,
        vaccination_id INTEGER NOT NULL,
        due_date TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE CASCADE,
        FOREIGN KEY (vaccination_id) REFERENCES vaccinations(id) ON DELETE CASCADE
      );
    ''');
    }
  }

  // ----------------------
  // Animal CRUD
  // ----------------------
  Map<String, dynamic> _normalizeAnimalForDb(Animal a) {
    final normalizedTagColor = (a.tagColor == "None") ? null : a.tagColor;
    final normalizedTag = normalizedTagColor == null ? "" : a.tag;

    final normalizedDamColor = (a.damColor == "None") ? null : a.damColor;
    final normalizedDam = a.dam;

    final normalizedSireColor = (a.sireColor == "None") ? null : a.sireColor;
    final normalizedSire = a.sire;

    return {
      'id': a.id,
      'tag': normalizedTag,
      'tagColor': normalizedTagColor,
      'eid': a.eid,
      'species': a.species,
      'sex': a.sex,
      'breed': a.breed,
      'birthDate': a.birthDate,
      'birthWeight': a.birthWeight,
      'dam': normalizedDam,
      'damColor': normalizedDamColor,
      'sire': normalizedSire,
      'sireColor': normalizedSireColor,
      'notes': a.notes,
      'photoPath': a.photoPath,
    };
  }

  Future<int> insertAnimal(Animal animal) async {
    final db = await database;
    return db.insert('animals', _normalizeAnimalForDb(animal));
  }

  Future<int> updateAnimal(Animal animal) async {
    final db = await database;
    if (animal.id == null) {
      throw ArgumentError('updateAnimal called with null id');
    }
    return db.update(
      'animals',
      _normalizeAnimalForDb(animal),
      where: 'id = ?',
      whereArgs: [animal.id],
    );
  }

  Future<void> deleteAnimal(int animalId) async {
    final db = await database;
    await db.delete('animals', where: 'id = ?', whereArgs: [animalId]);
  }

  Future<List<Animal>> getAnimals() async {
    final db = await database;

    final res = await db.query('animals', orderBy: 'tag COLLATE NOCASE ASC');

    return res.map((e) => Animal.fromMap(e)).toList();
  }

// ----------------------
// Photo System (Multiple Photos)
// ----------------------
Future<String> saveImage(File imageFile) async {
  final Directory dir = await getApplicationDocumentsDirectory();
  final String newPath = join(
    dir.path,
    'animal_photos',
    '${DateTime.now().millisecondsSinceEpoch}.jpg',
  );

  await Directory(dirname(newPath)).create(recursive: true);

  // Save without compression (safe on all devices)
  final newImage = await imageFile.copy(newPath);
  return newImage.path;
}

Future<List<AnimalPhoto>> getPhotosForAnimal(int animalId) async {
  final db = await database;
  final result = await db.query(
    'animal_photos',
    where: 'animal_id = ?',
    whereArgs: [animalId],
  );
  return result.map((row) => AnimalPhoto.fromMap(row)).toList();
}

Future<int> insertAnimalPhoto(AnimalPhoto photo) async {
  final db = await database;
  return db.insert('animal_photos', photo.toMap());
}

Future<int> deleteAnimalPhoto(int id) async {
  final db = await database;
  return db.delete('animal_photos', where: 'id = ?', whereArgs: [id]);
}

Future<void> saveAnimalPhoto(String tag, String tagColor, File file) async {
  final db = await database;
  final path = await saveImage(file);

  await db.update(
    'animals',
    {'photoPath': path},
    where: 'tag = ? AND tagColor = ?',
    whereArgs: [tag, tagColor],
  );
}

Future<void> saveAnimalPhotoSimple(String tag, File file) async {
  final animal = await getAnimalByTagSimple(tag);
  if (animal == null) return;
  if (animal.tagColor == null) return;

  await saveAnimalPhoto(animal.tag, animal.tagColor!, file);
}

Future<String> saveBrandImage(File imageFile) async {
  final Directory dir = await getApplicationDocumentsDirectory();
  final String newPath = join(
    dir.path,
    'brand_images',
    '${DateTime.now().millisecondsSinceEpoch}.jpg',
  );

  await Directory(dirname(newPath)).create(recursive: true);

  final newImage = await imageFile.copy(newPath);
  return newImage.path;
}

  // ----------------------
  // Sales
  // ----------------------
  Future<int> insertSale(Sale s) async {
    final db = await database;
    return await db.insert('sales', s.toMap());
  }

  Future<int> updateSale(Sale sale) async {
    final db = await database;

    if (sale.id == null) {
      throw ArgumentError('updateSale called with null id');
    }

    return db.update(
      'sales',
      sale.toMap(),
      where: 'id = ?',
      whereArgs: [sale.id],
    );
  }

  Future<int> deleteSale(int id) async {
    final db = await database;
    return db.delete('sales', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Sale>> getSalesForAnimal(int animalId) async {
    final db = await database;

    final rows = await db.query(
      'sales',
      where: 'animal_id = ?',
      whereArgs: [animalId],
      orderBy: 'date DESC',
    );

    return rows.map((e) => Sale.fromMap(e)).toList();
  }

  Future<List<Sale>> getAllSales() async {
    final db = await database;

    final rows = await db.query('sales', orderBy: 'date DESC');

    return rows.map((row) => Sale.fromMap(row)).toList();
  }

  Future<Sale?> getLatestSaleForAnimal(int animalId) async {
    final db = await database;

    final result = await db.query(
      'sales',
      where: 'animal_id = ?',
      whereArgs: [animalId],
      orderBy: 'date DESC',
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Sale.fromMap(result.first);
  }

  // ----------------------
  // Group Helpers
  // ----------------------
  Future<Group> getOrCreateDeadGroup() async {
    final db = await database;
    final res = await db.query(
      'groups',
      where: 'name = ?',
      whereArgs: ['Dead'],
    );
    if (res.isNotEmpty) return Group.fromMap(res.first);

    final id = await db.insert('groups', {
      'name': 'Dead',
      'description': 'Animals that have died',
    });

    return Group(id: id, name: 'Dead', description: 'Animals that have died');
  }

  Future<Group> getOrCreateSoldGroup() async {
    final db = await database;
    final res = await db.query(
      'groups',
      where: 'name = ?',
      whereArgs: ['Sold'],
    );
    if (res.isNotEmpty) return Group.fromMap(res.first);

    final id = await db.insert('groups', {
      'name': 'Sold',
      'description': 'Animals that have been sold',
    });

    return Group(
      id: id,
      name: 'Sold',
      description: 'Animals that have been sold',
    );
  }

  Future<Group> getOrCreateBreedingGroup() async {
    final db = await database;
    final res = await db.query(
      'groups',
      where: 'name = ?',
      whereArgs: ['Breeding Group'],
    );
    if (res.isNotEmpty) return Group.fromMap(res.first);

    final id = await db.insert('groups', {
      'name': 'Breeding Group',
      'description': 'Animals used for breeding',
    });

    return Group(
      id: id,
      name: 'Breeding Group',
      description: 'Animals used for breeding',
    );
  }

  Future<int?> getGroupIdByName(String name) async {
    final db = await database;
    final result = await db.query(
      'groups',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return result.first['id'] as int;
  }

  // ----------------------
  // Transaction-safe versions
  // ----------------------
  Future<Group> getOrCreateDeadGroupTxn(DatabaseExecutor txn) async {
    final res = await txn.query(
      'groups',
      where: 'name = ?',
      whereArgs: ['Dead'],
    );
    if (res.isNotEmpty) return Group.fromMap(res.first);

    final id = await txn.insert('groups', {
      'name': 'Dead',
      'description': 'Animals that have died',
    });

    return Group(id: id, name: 'Dead', description: 'Animals that have died');
  }

  Future<Group> getOrCreateSoldGroupTxn(DatabaseExecutor txn) async {
    final res = await txn.query(
      'groups',
      where: 'name = ?',
      whereArgs: ['Sold'],
    );
    if (res.isNotEmpty) return Group.fromMap(res.first);

    final id = await txn.insert('groups', {
      'name': 'Sold',
      'description': 'Animals that have been sold',
    });

    return Group(
      id: id,
      name: 'Sold',
      description: 'Animals that have been sold',
    );
  }

  Future<Group> getOrCreateBreedingGroupTxn(DatabaseExecutor txn) async {
    final res = await txn.query(
      'groups',
      where: 'name = ?',
      whereArgs: ['Breeding Group'],
    );
    if (res.isNotEmpty) return Group.fromMap(res.first);

    final id = await txn.insert('groups', {
      'name': 'Breeding Group',
      'description': 'Animals used for breeding',
    });

    return Group(
      id: id,
      name: 'Breeding Group',
      description: 'Animals used for breeding',
    );
  }

  // ------------------------------------------------------------
  // POSSIBLE DAMS (female parents)
  // ------------------------------------------------------------
  Future<List<Animal>> getPossibleDams(String species) async {
    final db = await database;

    final femaleMap = {
      "Cattle": "Cow",
      "Sheep": "Ewe",
      "Goats": "Doe",
      "Pigs": "Sow",
      "Horses": "Mare",
      "Bison": "Cow",
      "Llamas": "Female",
      "Alpacas": "Female",
      "Other": "Female",
    };

    final femaleSex = femaleMap[species] ?? "Female";

    final deadGroupId = await getGroupIdByName("Dead");
    final soldGroupId = await getGroupIdByName("Sold");

    final result = await db.rawQuery(
      '''
    SELECT a.*
    FROM animals a
    LEFT JOIN animal_groups ag_dead 
      ON ag_dead.animal_id = a.id AND ag_dead.group_id = ?
    LEFT JOIN animal_groups ag_sold 
      ON ag_sold.animal_id = a.id AND ag_sold.group_id = ?
    WHERE a.species = ?
      AND a.sex = ?
      AND ag_dead.animal_id IS NULL
      AND ag_sold.animal_id IS NULL
    ORDER BY a.tag ASC
  ''',
      [deadGroupId, soldGroupId, species, femaleSex],
    );

    return result.map((row) => Animal.fromMap(row)).toList();
  }

  // ------------------------------------------------------------
  // POSSIBLE SIRES (male parents)
  // ------------------------------------------------------------
  Future<List<Animal>> getPossibleSires(String species) async {
    final db = await database;

    final maleMap = {
      "Cattle": "Bull",
      "Sheep": "Ram",
      "Goats": "Buck",
      "Pigs": "Boar",
      "Horses": "Stallion",
      "Bison": "Bull",
      "Llamas": "Male",
      "Alpacas": "Male",
      "Other": "Male",
    };

    final maleSex = maleMap[species] ?? "Male";

    final deadGroupId = await getGroupIdByName("Dead");
    final soldGroupId = await getGroupIdByName("Sold");

    final result = await db.rawQuery(
      '''
    SELECT a.*
    FROM animals a
    LEFT JOIN animal_groups ag_dead 
      ON ag_dead.animal_id = a.id AND ag_dead.group_id = ?
    LEFT JOIN animal_groups ag_sold 
      ON ag_sold.animal_id = a.id AND ag_sold.group_id = ?
    WHERE a.species = ?
      AND a.sex = ?
      AND ag_dead.animal_id IS NULL
      AND ag_sold.animal_id IS NULL
    ORDER BY a.tag ASC
  ''',
      [deadGroupId, soldGroupId, species, maleSex],
    );

    return result.map((row) => Animal.fromMap(row)).toList();
  }

  // ----------------------
  // Group Membership
  // ----------------------
  Future<void> addAnimalToGroup(int animalId, int groupId) async {
    final db = await database;
    await db.insert('animal_groups', {
      'animal_id': animalId,
      'group_id': groupId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeAnimalFromGroup(int animalId, int groupId) async {
    final db = await database;
    await db.delete(
      'animal_groups',
      where: 'animal_id = ? AND group_id = ?',
      whereArgs: [animalId, groupId],
    );
  }

  Future<List<Animal>> getAnimalsInGroup(int groupId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT a.*
      FROM animals a
      JOIN animal_groups ag ON ag.animal_id = a.id
      WHERE ag.group_id = ?
      ORDER BY a.tag ASC
    ''',
      [groupId],
    );

    return result.map((row) => Animal.fromMap(row)).toList();
  }

  Future<List<Group>> getAllGroups() async {
    final db = await database;
    final result = await db.query('groups', orderBy: 'name COLLATE NOCASE ASC');
    return result.map((row) => Group.fromMap(row)).toList();
  }

  Future<List<Map<String, dynamic>>> getAllAnimalGroupMemberships() async {
    final db = await database;

    return db.rawQuery('''
      SELECT ag.animal_id, ag.group_id, g.name AS groupName
      FROM animal_groups ag
      INNER JOIN groups g ON g.id = ag.group_id
      ORDER BY g.name COLLATE NOCASE ASC
    ''');
  }

  Future<List<Group>> getGroupsForAnimal(int animalId) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT g.*
      FROM groups g
      INNER JOIN animal_groups ag ON ag.group_id = g.id
      WHERE ag.animal_id = ?
      ORDER BY g.name COLLATE NOCASE ASC
    ''',
      [animalId],
    );

    return result.map((row) => Group.fromMap(row)).toList();
  }

  Future<int> createGroup(String name, {String? description}) async {
    final db = await database;

    return db.insert('groups', {
      'name': name,
      'description': description ?? '$name group',
    });
  }

  Future<void> deleteGroup(int groupId) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'animal_groups',
        where: 'group_id = ?',
        whereArgs: [groupId],
      );

      await txn.delete('groups', where: 'id = ?', whereArgs: [groupId]);
    });
  }

  Future<Map<int, Set<String>>> getAnimalGroupMembershipMap() async {
    final rows = await getAllAnimalGroupMemberships();

    final Map<int, Set<String>> map = {};

    for (final row in rows) {
      final int animalId = row['animal_id'] as int;
      final String groupName = row['groupName'] as String;

      map.putIfAbsent(animalId, () => <String>{});
      map[animalId]!.add(groupName);
    }

    return map;
  }

  Future<List<Animal>> getAnimalsByIds(List<int> ids) async {
    if (ids.isEmpty) return [];

    final db = await database;

    final rows = await db.query(
      'animals',
      where: 'id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: ids,
    );

    return rows.map((row) => Animal.fromMap(row)).toList();
  }

  // ----------------------
  // Animal lookups
  // ----------------------
  Future<Animal?> getAnimalById(int id) async {
    final db = await database;
    final result = await db.query(
      'animals',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return Animal.fromMap(result.first);
  }

  Future<List<Animal>> getAllAnimalsAsModels() async {
    final db = await database;
    final result = await db.query('animals', orderBy: 'tag ASC');

    return result.map((row) {
      final tagColor = row['tagColor'] as String?;
      final tag = tagColor == null ? "" : (row['tag'] as String? ?? "");

      final damColor = row['damColor'] as String?;
      final dam = damColor == null ? "" : (row['dam'] as String? ?? "");

      final sireColor = row['sireColor'] as String?;
      final sire = sireColor == null ? "" : (row['sire'] as String? ?? "");

      final normalized = Map<String, dynamic>.from(row)
        ..['tagColor'] = tagColor
        ..['tag'] = tag
        ..['damColor'] = damColor
        ..['dam'] = dam
        ..['sireColor'] = sireColor
        ..['sire'] = sire;

      return Animal.fromMap(normalized);
    }).toList();
  }

  // ----------------------
  // Vaccinations
  // ----------------------
  Future<int> insertVaccination(Vaccination v) async {
    final db = await database;
    return await db.insert('vaccinations', v.toMap());
  }

  Future<int> updateVaccination(Vaccination vaccination) async {
    final db = await database;

    if (vaccination.id == null) {
      throw ArgumentError('updateVaccination called with null id');
    }

    return db.update(
      'vaccinations',
      vaccination.toMap(),
      where: 'id = ?',
      whereArgs: [vaccination.id],
    );
  }

  Future<Vaccination?> getVaccinationById(int id) async {
    final db = await database;

    final res = await db.query(
      'vaccinations',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (res.isNotEmpty) {
      return Vaccination.fromMap(res.first);
    }
    return null;
  }

  Future<int> deleteVaccination(int id) async {
    final db = await database;
    return db.delete('vaccinations', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Vaccination>> getVaccinationsForAnimal(int animalId) async {
    final db = await database;

    final rows = await db.query(
      'vaccinations',
      where: 'animal_id = ?',
      whereArgs: [animalId],
      orderBy: 'date DESC',
    );

    return rows.map((e) => Vaccination.fromMap(e)).toList();
  }

  // ----------------------
  // Treatments
  // ----------------------
  Future<int> insertTreatment(Treatment t) async {
    final db = await database;
    return await db.insert('treatments', t.toMap());
  }

  Future<int> updateTreatment(Treatment treatment) async {
    final db = await database;

    if (treatment.id == null) {
      throw ArgumentError('updateTreatment called with null id');
    }

    return db.update(
      'treatments',
      treatment.toMap(),
      where: 'id = ?',
      whereArgs: [treatment.id],
    );
  }

  Future<int> deleteTreatment(int id) async {
    final db = await database;
    return db.delete('treatments', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Treatment>> getTreatmentsForAnimal(int animalId) async {
    final db = await database;

    final rows = await db.query(
      'treatments',
      where: 'animal_id = ?',
      whereArgs: [animalId],
      orderBy: 'date DESC',
    );

    return rows.map((e) => Treatment.fromMap(e)).toList();
  }

  // ----------------------
  // Weaning
  // ----------------------
  Future<int> insertWeaning(Weaning weaning) async {
    final db = await database;
    return db.insert('weaning', weaning.toMap());
  }

  Future<int> updateWeaning(Weaning weaning) async {
    final db = await database;
    if (weaning.id == null) {
      throw ArgumentError('updateWeaning called with null id');
    }
    return db.update(
      'weaning',
      weaning.toMap(),
      where: 'id = ?',
      whereArgs: [weaning.id],
    );
  }

  Future<int> deleteWeaning(int id) async {
    final db = await database;
    return db.delete('weaning', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Weaning>> getWeaningForAnimal(int animalId) async {
    final db = await database;
    final result = await db.query(
      'weaning',
      where: 'animal_id = ?',
      whereArgs: [animalId],
      orderBy: 'date DESC',
    );
    return result.map((row) => Weaning.fromMap(row)).toList();
  }

  // ----------------------
  // Mark sold / dead
  // ----------------------
  Future<void> markAnimalSold({required Sale sale}) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.insert('sales', sale.toMap());

      final soldGroup = await getOrCreateSoldGroupTxn(txn);

      await txn.delete(
        'animal_groups',
        where: 'animal_id = ?',
        whereArgs: [sale.animalId],
      );

      await txn.insert('animal_groups', {
        'animal_id': sale.animalId,
        'group_id': soldGroup.id,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  Future<void> markAnimalDead(int animalId) async {
    final db = await database;

    await db.transaction((txn) async {
      final deadGroup = await getOrCreateDeadGroupTxn(txn);

      await txn.delete(
        'animal_groups',
        where: 'animal_id = ?',
        whereArgs: [animalId],
      );

      await txn.insert('animal_groups', {
        'animal_id': animalId,
        'group_id': deadGroup.id,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }
  // ------------------------------------------------------------
  // BOOSTER REMINDER METHODS
  // ------------------------------------------------------------

  Future<int> insertBoosterReminder(
    int animalId,
    int vaccinationId,
    DateTime dueDate,
  ) async {
    final db = await database;

    return await db.insert('booster_reminders', {
      'animal_id': animalId,
      'vaccination_id': vaccinationId,
      'due_date': dueDate.toIso8601String(),
      'completed': 0,
    });
  }

  Future<List<Map<String, dynamic>>> getAllBoosterReminders() async {
    final db = await database;
    return await db.query('booster_reminders', orderBy: 'due_date ASC');
  }

  Future<List<Map<String, dynamic>>> getUpcomingBoosters() async {
    final db = await database;

    return await db.rawQuery('''
    SELECT booster_reminders.*,
           vaccinations.vaccine AS vaccine_name
    FROM booster_reminders
    JOIN vaccinations
      ON vaccinations.id = booster_reminders.vaccination_id
    WHERE booster_reminders.completed = 0
    ORDER BY booster_reminders.due_date ASC
  ''');
  }

  Future<List<Map<String, dynamic>>> getOverdueBoosters() async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    return await db.query(
      'booster_reminders',
      where: 'completed = 0 AND due_date < ?',
      whereArgs: [now],
      orderBy: 'due_date ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getBoostersDueThisWeek() async {
    final db = await database;

    final now = DateTime.now();
    final weekFromNow = now.add(const Duration(days: 7));

    return await db.query(
      'booster_reminders',
      where: 'completed = 0 AND due_date >= ? AND due_date <= ?',
      whereArgs: [now.toIso8601String(), weekFromNow.toIso8601String()],
      orderBy: 'due_date ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getBoostersDueThisMonth() async {
    final db = await database;

    final now = DateTime.now();
    final monthFromNow = DateTime(now.year, now.month + 1, now.day);

    return await db.query(
      'booster_reminders',
      where: 'completed = 0 AND due_date >= ? AND due_date <= ?',
      whereArgs: [now.toIso8601String(), monthFromNow.toIso8601String()],
      orderBy: 'due_date ASC',
    );
  }

  Future<void> completeBoosterReminder(int id) async {
    final db = await database;

    await db.update(
      'booster_reminders',
      {'completed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteBoosterReminder(int id) async {
    final db = await database;

    await db.delete('booster_reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateBoosterDueDate(int id, String newDueDate) async {
    final db = await database;

    await db.update(
      'booster_reminders',
      {'due_date': newDueDate},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markBoosterComplete(int id) async {
    final db = await database;

    await db.update(
      'booster_reminders',
      {'completed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ----------------------
  // Convenience Lookups
  // ----------------------
  Future<Animal?> getAnimalByTagSimple(String tag) async {
    final db = await database;

    final result = await db.query(
      'animals',
      where: 'tag = ?',
      whereArgs: [tag],
    );

    if (result.isEmpty) return null;

    final withColor = result.where((row) => row['tagColor'] != null);
    if (withColor.isNotEmpty) {
      return Animal.fromMap(withColor.first);
    }

    return Animal.fromMap(result.first);
  }

  Future<Animal?> getAnimalByTag(String tag, String? tagColor) async {
    final db = await database;

    // Treat "None" as NULL in the database
    if (tagColor == null || tagColor == "None") {
      final result = await db.query(
        'animals',
        where: 'tag = ? AND tagColor IS NULL',
        whereArgs: [tag],
        limit: 1,
      );

      if (result.isNotEmpty) {
        return Animal.fromMap(result.first);
      }
      return null;
    }

    // Normal lookup for real colors (including "Other")
    final result = await db.query(
      'animals',
      where: 'tag = ? AND tagColor = ?',
      whereArgs: [tag, tagColor],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Animal.fromMap(result.first);
    }

    return null;
  }

  Future<bool> tagExists(String tag, String? tagColor) async {
    final db = await database;

    // "None" means NULL in DB
    if (tagColor == null || tagColor == "None") {
      final result = await db.rawQuery(
        '''
      SELECT COUNT(*)
      FROM animals
      WHERE tag = ? AND tagColor IS NULL
      ''',
        [tag],
      );

      final count = Sqflite.firstIntValue(result) ?? 0;
      return count > 0;
    }

    // Normal check
    final result = await db.rawQuery(
      '''
    SELECT COUNT(*)
    FROM animals
    WHERE tag = ? AND tagColor = ?
    ''',
      [tag, tagColor],
    );

    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  // ----------------------
  // Dashboard
  // ----------------------
  Future<int> countActiveAnimals() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT COUNT(*)
      FROM animals a
      LEFT JOIN animal_groups ag_sold 
        ON ag_sold.animal_id = a.id
        AND ag_sold.group_id = (SELECT id FROM groups WHERE name = 'Sold')
      LEFT JOIN animal_groups ag_dead 
        ON ag_dead.animal_id = a.id
        AND ag_dead.group_id = (SELECT id FROM groups WHERE name = 'Dead')
      WHERE ag_sold.group_id IS NULL
        AND ag_dead.group_id IS NULL
    ''');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countSoldAnimals() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT COUNT(*)
      FROM animal_groups ag
      JOIN groups g ON g.id = ag.group_id
      WHERE g.name = 'Sold'
    ''');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countDeadAnimals() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT COUNT(*)
      FROM animal_groups ag
      JOIN groups g ON g.id = ag.group_id
      WHERE g.name = 'Dead'
    ''');

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countAnimalsBySpecies(String species) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM animals
      WHERE species = ?
      ''',
      [species],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countAnimalsAddedThisMonth() async {
    final db = await database;

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1).toIso8601String();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM animals
      WHERE birthDate >= ?
      ''',
      [start],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countAnimalsSoldThisMonth() async {
    final db = await database;

    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1).toIso8601String();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM sales
      WHERE date >= ?
      ''',
      [start],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countVaccinationsThisWeek() async {
    final db = await database;

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    ).toIso8601String();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM vaccinations
      WHERE date >= ?
      ''',
      [start],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countTreatmentsThisWeek() async {
    final db = await database;

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    ).toIso8601String();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM treatments
      WHERE date >= ?
      ''',
      [start],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countWeaningThisWeek() async {
    final db = await database;

    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    ).toIso8601String();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM weaning
      WHERE date >= ?
      ''',
      [start],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<String, int>> getDashboardAlerts() async {
    final active = await countActiveAnimals();
    final sold = await countSoldAnimals();
    final dead = await countDeadAnimals();
    final added = await countAnimalsAddedThisMonth();
    final soldThisMonth = await countAnimalsSoldThisMonth();
    final vaccThisWeek = await countVaccinationsThisWeek();
    final treatThisWeek = await countTreatmentsThisWeek();
    final weanThisWeek = await countWeaningThisWeek();

    return {
      'active': active,
      'sold': sold,
      'dead': dead,
      'addedThisMonth': added,
      'soldThisMonth': soldThisMonth,
      'vaccinationsThisWeek': vaccThisWeek,
      'treatmentsThisWeek': treatThisWeek,
      'weaningThisWeek': weanThisWeek,
    };
  }

  // ----------------------
  // Quick Actions
  // ----------------------
  Future<void> insertQuickAction(String type, String name) async {
    if (name.trim().isEmpty) return;

    final db = await database;

    await db.insert(
      'quick_actions',
      {'type': type, 'name': name.trim()},
      conflictAlgorithm: ConflictAlgorithm.ignore, // prevents duplicates
    );
  }

  Future<List<String>> getQuickActions(String type) async {
    final db = await database;

    final result = await db.query(
      'quick_actions',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'id DESC',
    );

    return result.map((row) => row['name'] as String).toList();
  }

  // ----------------------
  // BRAND CRUD (MULTI-BRAND)
  // ----------------------

  // Get all brand cards
  Future<List<BrandInfo>> getAllBrands() async {
    final db = await database;

    final result = await db.query(
      'brands',
      orderBy: 'brand_name COLLATE NOCASE',
    );

    return result.map((map) => BrandInfo.fromMap(map)).toList();
  }

  // Get a single brand by ID
  Future<BrandInfo?> getBrandById(int id) async {
    final db = await database;

    final result = await db.query(
      'brands',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return BrandInfo.fromMap(result.first);
  }

  // Insert a new brand card
  Future<int> insertBrand(BrandInfo info) async {
    final db = await database;
    return await db.insert('brands', info.toMap());
  }

  // Update an existing brand card
  Future<int> updateBrand(BrandInfo info) async {
    final db = await database;

    if (info.id == null) {
      throw Exception("updateBrand called without an ID");
    }

    return await db.update(
      'brands',
      info.toMap(),
      where: 'id = ?',
      whereArgs: [info.id],
    );
  }

  // Delete a brand card
  Future<int> deleteBrand(int id) async {
    final db = await database;

    return await db.delete('brands', where: 'id = ?', whereArgs: [id]);
  }

  // ----------------------
  // Search
  // ----------------------
  Future<List<Animal>> searchAnimals(String query) async {
    final db = await database;

    final q = '%${query.toLowerCase()}%';

    final result = await db.rawQuery(
      '''
      SELECT *
      FROM animals
      WHERE LOWER(tag) LIKE ?
         OR LOWER(eid) LIKE ?
         OR LOWER(notes) LIKE ?
         OR LOWER(breed) LIKE ?
         OR LOWER(species) LIKE ?
      ORDER BY tag ASC
      ''',
      [q, q, q, q, q],
    );

    return result.map((row) => Animal.fromMap(row)).toList();
  }

  // ----------------------
  // Recent Activity
  // ----------------------
  Future<List<Map<String, dynamic>>> getRecentActivity() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT 'animal' AS type, id, birthDate AS date
      FROM animals
      WHERE birthDate IS NOT NULL

      UNION ALL

      SELECT 'sale' AS type, id, date
      FROM sales

      UNION ALL

      SELECT 'vaccination' AS type, id, date
      FROM vaccinations

      UNION ALL

      SELECT 'treatment' AS type, id, date
      FROM treatments

      UNION ALL

      SELECT 'weaning' AS type, id, date
      FROM weaning

      ORDER BY date DESC
      LIMIT 50
    ''');

    return result;
  }
}
