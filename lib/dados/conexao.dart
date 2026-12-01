import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class Conexao {
  Future<Database>? _abertura;

  Future<Database> abrirConexao() => _abertura ??= _abrir();

  Future<Database> _abrir() async {
    try {
      final pasta = await getDatabasesPath();
      return await openDatabase(
        path.join(pasta, 'agenda_pessoas.db'),
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, versao) async {
          await db.execute('''
            CREATE TABLE usuarios (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nome TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              senha_hash TEXT NOT NULL,
              senha_sal TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE pessoas (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              usuario_id INTEGER NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
              nome TEXT NOT NULL,
              email TEXT NOT NULL,
              idade INTEGER NOT NULL CHECK (idade >= 0),
              telefone TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE INDEX pessoas_por_usuario
            ON pessoas (usuario_id, nome COLLATE NOCASE)
          ''');
        },
      );
    } catch (_) {
      _abertura = null;
      rethrow;
    }
  }
}
