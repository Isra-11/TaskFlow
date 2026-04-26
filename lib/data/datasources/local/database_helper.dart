import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'taskflow.db');

  return await openDatabase(
    path,
    version: 1,
    onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    },
    onCreate: _onCreate,
  );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        avatar TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Projects table
    await db.execute('''
      CREATE TABLE projects (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        color INTEGER NOT NULL,
        owner_id TEXT NOT NULL,
        member_ids TEXT DEFAULT '[]',
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Tasks table
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        status TEXT NOT NULL DEFAULT 'todo',
        priority TEXT NOT NULL DEFAULT 'medium',
        due_date TEXT,
        project_id TEXT,
        creator_id TEXT NOT NULL,
        assignee_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE SET NULL,
        FOREIGN KEY (creator_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (assignee_id) REFERENCES users(id) ON DELETE SET NULL
      )
    ''');

    // Sessions table (for auth persistence)
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await _insertDemoData(db);
  }

  Future<void> _insertDemoData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Demo users
    await db.insert('users', {
      'id': 'user_1',
      'name': 'Alice Martin',
      'email': 'alice@taskflow.com',
      'password_hash': 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f',
      'avatar': null,
      'created_at': now,
    });
    await db.insert('users', {
      'id': 'user_2',
      'name': 'Bob Dupont',
      'email': 'bob@taskflow.com',
      'password_hash': 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f',
      'avatar': null,
      'created_at': now,
    });

    // Demo project
    await db.insert('projects', {
      'id': 'proj_1',
      'title': 'Application Mobile',
      'description': 'Développement de l\'app TaskFlow',
      'color': 0xFF6C63FF,
      'owner_id': 'user_1',
      'member_ids': '["user_1","user_2"]',
      'created_at': now,
      'updated_at': null,
    });

    // Demo tasks
    await db.insert('tasks', {
      'id': 'task_1',
      'title': 'Configurer l\'environnement Flutter',
      'description': 'Installer Flutter SDK et configurer VS Code',
      'status': 'done',
      'priority': 'high',
      'due_date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      'project_id': 'proj_1',
      'creator_id': 'user_1',
      'assignee_id': 'user_1',
      'created_at': now,
      'updated_at': null,
    });
    await db.insert('tasks', {
      'id': 'task_2',
      'title': 'Implémenter l\'authentification',
      'description': 'Login, register et gestion de session',
      'status': 'in_progress',
      'priority': 'high',
      'due_date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      'project_id': 'proj_1',
      'creator_id': 'user_1',
      'assignee_id': 'user_2',
      'created_at': now,
      'updated_at': null,
    });
    await db.insert('tasks', {
      'id': 'task_3',
      'title': 'Créer les écrans principaux',
      'description': 'Home, tâches, projets et profil',
      'status': 'todo',
      'priority': 'medium',
      'due_date': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
      'project_id': 'proj_1',
      'creator_id': 'user_1',
      'assignee_id': null,
      'created_at': now,
      'updated_at': null,
    });
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}