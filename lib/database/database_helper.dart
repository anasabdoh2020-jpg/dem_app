import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/device_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'devices.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE devices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device_number TEXT NOT NULL UNIQUE,
        device_type TEXT,
        programming_method TEXT,
        device_status TEXT,
        battalion TEXT,
        company TEXT,
        platoon TEXT,
        receiver_name TEXT,
        receipt_date TEXT,
        antennas INTEGER DEFAULT 0,
        batteries INTEGER DEFAULT 0,
        charging_bases INTEGER DEFAULT 0,
        chargers INTEGER DEFAULT 0,
        cables INTEGER DEFAULT 0,
        braids INTEGER DEFAULT 0,
        headphones INTEGER DEFAULT 0,
        device_bases INTEGER DEFAULT 0,
        delivering_party TEXT,
        month TEXT,
        notes TEXT,
        requirements TEXT,
        other TEXT,
        entry_date TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('CREATE INDEX idx_device_number ON devices(device_number)');
    await db.execute('CREATE INDEX idx_device_type ON devices(device_type)');
    await db.execute('CREATE INDEX idx_device_status ON devices(device_status)');
    await db.execute('CREATE INDEX idx_battalion ON devices(battalion)');
    await db.execute('CREATE INDEX idx_receiver_name ON devices(receiver_name)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {}

  Future<int> insertDevice(DeviceModel device) async {
    Database db = await database;
    return await db.insert('devices', device.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> insertDevices(List<DeviceModel> devices) async {
    Database db = await database;
    int count = 0;
    for (var device in devices) {
      try {
        await db.insert('devices', device.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace);
        count++;
      } catch (e) {
        print('Error inserting device ${device.deviceNumber}: $e');
      }
    }
    return count;
  }

  Future<List<DeviceModel>> getAllDevices() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => DeviceModel.fromMap(maps[i]));
  }

  Future<DeviceModel?> getDeviceById(int id) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return DeviceModel.fromMap(maps.first);
    }
    return null;
  }

  Future<DeviceModel?> getDeviceByNumber(String deviceNumber) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      where: 'device_number = ?',
      whereArgs: [deviceNumber],
    );
    if (maps.isNotEmpty) {
      return DeviceModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateDevice(DeviceModel device) async {
    Database db = await database;
    return await db.update(
      'devices',
      device.toMap(),
      where: 'id = ?',
      whereArgs: [device.id],
    );
  }

  Future<int> deleteDevice(int id) async {
    Database db = await database;
    return await db.delete(
      'devices',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllDevices() async {
    Database db = await database;
    await db.delete('devices');
  }

  Future<List<DeviceModel>> searchDevices(String query) async {
    Database db = await database;
    final String searchPattern = '%$query%';
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      where: '''
        device_number LIKE ? OR 
        receiver_name LIKE ? OR 
        device_type LIKE ? OR 
        battalion LIKE ? OR
        company LIKE ? OR
        device_status LIKE ?
      ''',
      whereArgs: [
        searchPattern,
        searchPattern,
        searchPattern,
        searchPattern,
        searchPattern,
        searchPattern,
      ],
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => DeviceModel.fromMap(maps[i]));
  }

  Future<List<DeviceModel>> filterDevices({
    String? deviceType,
    String? deviceStatus,
    String? battalion,
    String? deliveringParty,
  }) async {
    Database db = await database;
    List<String> conditions = [];
    List<dynamic> args = [];
    
    if (deviceType != null && deviceType.isNotEmpty) {
      conditions.add('device_type = ?');
      args.add(deviceType);
    }
    if (deviceStatus != null && deviceStatus.isNotEmpty) {
      conditions.add('device_status = ?');
      args.add(deviceStatus);
    }
    if (battalion != null && battalion.isNotEmpty) {
      conditions.add('battalion = ?');
      args.add(battalion);
    }
    if (deliveringParty != null && deliveringParty.isNotEmpty) {
      conditions.add('delivering_party = ?');
      args.add(deliveringParty);
    }
    
    final String whereClause = conditions.isNotEmpty ? conditions.join(' AND ') : null;
    final List<Map<String, dynamic>> maps = await db.query(
      'devices',
      where: whereClause,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => DeviceModel.fromMap(maps[i]));
  }

  Future<Map<String, dynamic>> getStatistics() async {
    Database db = await database;
    final totalCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM devices')
    ) ?? 0;
    
    final statusCount = await db.rawQuery('''
      SELECT device_status, COUNT(*) as count 
      FROM devices 
      GROUP BY device_status
    ''');
    
    final typeCount = await db.rawQuery('''
      SELECT device_type, COUNT(*) as count 
      FROM devices 
      GROUP BY device_type
    ''');
    
    final battalionCount = await db.rawQuery('''
      SELECT battalion, COUNT(*) as count 
      FROM devices 
      WHERE battalion IS NOT NULL AND battalion != ''
      GROUP BY battalion
    ''');
    
    return {
      'total': totalCount,
      'byStatus': statusCount,
      'byType': typeCount,
      'byBattalion': battalionCount,
    };
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
