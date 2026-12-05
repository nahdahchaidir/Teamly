import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../shared/models/teamly_models.dart';

abstract interface class TeamlyLocalDatabase {
  Future<UserModel?> getDemoAccount(String email);
  Future<UserModel?> authenticateDemoAccount(String email, String password);
  Future<UserModel?> authenticateLocalAccount(String email, String password);
  Future<UserModel> registerLocalAccount({
    required String name,
    required String email,
    required String password,
  });
  Future<Map<String, dynamic>?> readDemoWorkspace();
  Future<void> saveDemoWorkspace(Map<String, dynamic> workspace);
  Future<Map<String, dynamic>?> readLocalWorkspace(int userId);
  Future<void> saveLocalWorkspace(
    int userId,
    Map<String, dynamic> workspace,
  );
}

class SqliteTeamlyLocalDatabase implements TeamlyLocalDatabase {
  SqliteTeamlyLocalDatabase({
    DatabaseFactory? factory,
    Future<String> Function()? databasePathProvider,
  })  : _factory = factory ?? databaseFactory,
        _databasePathProvider = databasePathProvider ?? getDatabasesPath;

  static const _databaseName = 'teamly.db';
  static const _workspaceKey = 'demo_workspace';
  static const _memberDemoSalt = 'AAECAwQFBgcICQoLDA0ODw==';
  static const _memberDemoHash = 'h97iI99Fn0wtOliL9xzwIaBSix8lg/8IbsLgLL7ZTv4=';
  static const _managerDemoSalt = 'EBESExQVFhcYGRobHB0eHw==';
  static const _managerDemoHash =
      '+lEzL2u4zqbwxWd99APMFJY1ydIzGKiHfWzc0HbcmBg=';
  static const _passwordIterations = 120000;
  static const _passwordBits = 256;

  final DatabaseFactory _factory;
  final Future<String> Function() _databasePathProvider;
  Future<Database>? _database;

  Future<Database> get _db => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final directory = await _databasePathProvider();
    return _factory.openDatabase(
      path.join(directory, _databaseName),
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE demo_accounts (
              id INTEGER PRIMARY KEY,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              role TEXT NOT NULL,
              password_salt TEXT NOT NULL,
              password_hash TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE workspace_cache (
              cache_key TEXT PRIMARY KEY,
              payload TEXT NOT NULL
            )
          ''');
          await _createLocalAccountsTable(db);
        },
        onUpgrade: (db, oldVersion, _) async {
          if (oldVersion < 2) await _createLocalAccountsTable(db);
          if (oldVersion < 3) {
            await db.execute(
              "ALTER TABLE demo_accounts ADD COLUMN password_salt TEXT NOT NULL DEFAULT ''",
            );
            await db.execute(
              "ALTER TABLE demo_accounts ADD COLUMN password_hash TEXT NOT NULL DEFAULT ''",
            );
          }
        },
        onOpen: (db) async {
          await db.insert(
            'demo_accounts',
            {
              'id': 1,
              'name': 'Nahda Fauziah Chaidir',
              'email': 'nafaucha@gmail.com',
              'role': 'Frontend Developer',
              'password_salt': _memberDemoSalt,
              'password_hash': _memberDemoHash,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
          await db.update(
            'demo_accounts',
            {
              'password_salt': _memberDemoSalt,
              'password_hash': _memberDemoHash,
            },
            where: 'email = ?',
            whereArgs: ['nafaucha@gmail.com'],
          );
          await db.insert(
            'demo_accounts',
            {
              'id': 2,
              'name': 'Admin Teamly',
              'email': 'admin@teamly.com',
              'role': 'Project Manager',
              'password_salt': _managerDemoSalt,
              'password_hash': _managerDemoHash,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
          await db.update(
            'demo_accounts',
            {
              'password_salt': _managerDemoSalt,
              'password_hash': _managerDemoHash,
            },
            where: 'email = ?',
            whereArgs: ['admin@teamly.com'],
          );
        },
      ),
    );
  }

  @override
  Future<UserModel?> getDemoAccount(String email) async {
    final db = await _db;
    final rows = await db.query(
      'demo_accounts',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromJson(rows.first);
  }

  @override
  Future<UserModel?> authenticateLocalAccount(
    String email,
    String password,
  ) async {
    return _authenticateAccount(
      table: 'local_accounts',
      email: email,
      password: password,
    );
  }

  @override
  Future<UserModel?> authenticateDemoAccount(
    String email,
    String password,
  ) async {
    return _authenticateAccount(
      table: 'demo_accounts',
      email: email,
      password: password,
    );
  }

  Future<UserModel?> _authenticateAccount({
    required String table,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _db;
    final rows = await db.query(
      table,
      columns: [
        'id',
        'name',
        'email',
        'role',
        'password_salt',
        'password_hash'
      ],
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final salt = base64Decode(row['password_salt']! as String);
    final expectedHash = base64Decode(row['password_hash']! as String);
    final actualHash = await _derivePasswordHash(password, salt);
    if (!_constantTimeEquals(expectedHash, actualHash)) return null;

    return UserModel.fromJson(row);
  }

  @override
  Future<UserModel> registerLocalAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = name.trim();
    if (normalizedName.isEmpty || !normalizedEmail.contains('@')) {
      throw const FormatException('Nama dan email yang valid wajib diisi.');
    }
    if (password.length < 8) {
      throw const FormatException('Password minimal 8 karakter.');
    }

    final db = await _db;
    final existingDemo = await db.query(
      'demo_accounts',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    final existingLocal = await db.query(
      'local_accounts',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (existingDemo.isNotEmpty || existingLocal.isNotEmpty) {
      throw const FormatException('Email sudah terdaftar di perangkat ini.');
    }

    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hash = await _derivePasswordHash(password, salt);
    final user = UserModel(
      id: DateTime.now().microsecondsSinceEpoch,
      name: normalizedName,
      email: normalizedEmail,
      role: 'Project Manager',
    );

    await db.insert('local_accounts', {
      ...user.toJson(),
      'password_salt': base64Encode(salt),
      'password_hash': base64Encode(hash),
    });
    return user;
  }

  @override
  Future<Map<String, dynamic>?> readDemoWorkspace() async {
    return _readWorkspace(_workspaceKey);
  }

  @override
  Future<void> saveDemoWorkspace(Map<String, dynamic> workspace) =>
      _saveWorkspace(_workspaceKey, workspace);

  @override
  Future<Map<String, dynamic>?> readLocalWorkspace(int userId) =>
      _readWorkspace('user_$userId');

  @override
  Future<void> saveLocalWorkspace(
    int userId,
    Map<String, dynamic> workspace,
  ) =>
      _saveWorkspace('user_$userId', workspace);

  Future<Map<String, dynamic>?> _readWorkspace(String key) async {
    final db = await _db;
    final rows = await db.query(
      'workspace_cache',
      columns: ['payload'],
      where: 'cache_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload']! as String);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Data workspace lokal tidak valid.');
    }
    return decoded;
  }

  Future<void> _saveWorkspace(
    String key,
    Map<String, dynamic> workspace,
  ) async {
    final db = await _db;
    await db.insert(
      'workspace_cache',
      {'cache_key': key, 'payload': jsonEncode(workspace)},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _createLocalAccountsTable(Database db) => db.execute('''
        CREATE TABLE local_accounts (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          role TEXT NOT NULL,
          password_salt TEXT NOT NULL,
          password_hash TEXT NOT NULL
        )
      ''');

  Future<List<int>> _derivePasswordHash(
    String password,
    List<int> salt,
  ) async {
    final key = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _passwordIterations,
      bits: _passwordBits,
    ).deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return key.extractBytes();
  }

  bool _constantTimeEquals(List<int> first, List<int> second) {
    var difference = first.length ^ second.length;
    final length = min(first.length, second.length);
    for (var index = 0; index < length; index++) {
      difference |= first[index] ^ second[index];
    }
    return difference == 0;
  }

  Future<void> close() async {
    final database = _database;
    if (database == null) return;
    await (await database).close();
    _database = null;
  }
}
