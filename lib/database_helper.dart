import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Construtor privado
  DatabaseHelper._init();

  // Recupera o banco de dados
  Future<Database> get database async {
    print("✅Recuperando o banco de dados");
    if (_database != null) return _database!;
    _database = await _initDB('reportit.db');
    return _database!;
  }

  // Criação do banco de dados
  Future<Database> _initDB(String filePath) async {
    print("✅Iniciando o banco de dados");
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      //onUpgrade: _upgradeDB
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 5) {
    await db.execute("ALTER TABLE denuncias ADD COLUMN endereco TEXT;");
  }
}

  // Criação das tabelas
  Future _createDB(Database db, int version) async {
    print("✅Criando as tabelas do banco de dados");
    // Criação das tabelas
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT,
        email TEXT UNIQUE,
        senha TEXT,
        cidade TEXT,
        bairro TEXT,
        criado_em TEXT,
        admin INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT,
        icone TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE denuncias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        usuario_id INTEGER,
        categoria_id INTEGER,
        titulo TEXT,
        endereco TEXT,
        descricao TEXT,
        latitude REAL,
        longitude REAL,
        foto TEXT,
        status TEXT,
        criado_em TEXT,
        atualizado_em TEXT,
        FOREIGN KEY (usuario_id) REFERENCES usuarios (id),
        FOREIGN KEY (categoria_id) REFERENCES categorias (id)
      )
    ''');

    // Popula dados iniciais (setup automático)
    await setup(db);
  }

  Future<void> setup(Database db) async {
    // Verifica se já existem categorias
    final categoriasExistem = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM categorias'),
    );

    if (categoriasExistem == 0) {
      // Insere categorias padrão
      final categorias = [
        {'nome': 'Buraco na rua', 'icone': '🕳️'},
        {'nome': 'Iluminação pública', 'icone': '💡'},
        {'nome': 'Lixo acumulado', 'icone': '🗑️'},
        {'nome': 'Poluição sonora', 'icone': '🔊'},
        {'nome': 'Vazamento de água', 'icone': '💧'},
      ];

      for (var cat in categorias) {
        await db.insert('categorias', cat);
      }
      print('✅Categorias iniciais criadas no banco de dados.');
    }

    // Verifica se há usuário de teste
    final usuariosExistem = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM usuarios'),
    );

    if (usuariosExistem == 0) {
      await db.insert('usuarios', {
        'nome': 'Admin',
        'email': 'admin@gmail.com',
        'senha': 'admin',
        'cidade': '-',
        'bairro': '-',
        'criado_em': DateTime.now().toString(),
        'admin': 1
      });
      print('✅Usuário Admin criado no banco de dados.');
    }
  }

  // Cadastra um novo usuário
  Future<int> cadastrarUsuario(Map<String, dynamic> usuario) async {
    final db = await instance.database;
    return await db.insert('usuarios', usuario);
  }

  //Cadastrar denuncia
  Future<int> cadastrarDenuncia(Map<String, dynamic> denuncia) async {
    final db = await instance.database;
    return await db.insert('denuncias', denuncia);
  }

  // Login de usuário
  Future<Map<String, dynamic>?> loginUsuario(String email, String senha) async {
    final db = await instance.database;
    final result = await db.query(
      'usuarios',
      where: 'email = ? AND senha = ?',
      whereArgs: [email, senha],
    );

    if (result.isNotEmpty) {
      return result.first;
    } else {
      return null;
    }
  }

  Future<int> deletarDenuncia(int id) async {
    final db = await instance.database;
    return await db.delete('denuncias', where: 'id = ?', whereArgs: [id]);
  }

  // Buscar categorias
  Future<List<Map<String, dynamic>>> getCategorias() async {
    final db = await instance.database;
    return await db.query('categorias');
  }

  // Buscar denúncias
  Future<List<Map<String, dynamic>>> getDenuncias() async {
    final db = await instance.database;
    return await db.query('denuncias');
  }

  Future<List<Map<String, dynamic>>> getDenuncia(int id) async {
    final db = await instance.database;
    return await db.query('denuncias', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> atualizarDenuncia(int id, Map<String, dynamic> denuncia) async {
    final db = await instance.database;
    return await db.update('denuncias', denuncia, where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}