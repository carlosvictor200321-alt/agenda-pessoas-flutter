import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:sqflite/sqflite.dart';

import '../modelos/usuario.dart';
import 'conexao.dart';

class EmailJaCadastrado implements Exception {
  const EmailJaCadastrado();
}

class BancoUsuario {
  BancoUsuario(this._conexao);

  final Conexao _conexao;

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final sorteio = Random.secure();
    final sal = List<int>.generate(16, (_) => sorteio.nextInt(256));
    final hash = await _derivarSenha(senha, sal);
    final db = await _conexao.abrirConexao();
    try {
      await db.insert('usuarios', {
        'nome': nome.trim(),
        'email': email.trim().toLowerCase(),
        'senha_hash': base64Encode(hash),
        'senha_sal': base64Encode(sal),
      });
    } on DatabaseException catch (erro) {
      if (erro.isUniqueConstraintError()) throw const EmailJaCadastrado();
      rethrow;
    }
  }

  Future<Usuario?> autenticar(String email, String senha) async {
    final db = await _conexao.abrirConexao();
    final linhas = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (linhas.isEmpty) return null;

    final registro = linhas.single;
    final esperado = base64Decode(registro['senha_hash'] as String);
    final sal = base64Decode(registro['senha_sal'] as String);
    final recebido = await _derivarSenha(senha, sal);
    if (!_compararBytes(esperado, recebido)) return null;

    return Usuario(id: registro['id'] as int, nome: registro['nome'] as String);
  }
}

Future<List<int>> _derivarSenha(String senha, List<int> sal) =>
    Isolate.run(() async {
      final algoritmo = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: 600000,
        bits: 256,
      );
      final chave = await algoritmo.deriveKey(
        secretKey: SecretKey(utf8.encode(senha)),
        nonce: sal,
      );
      return chave.extractBytes();
    });

bool _compararBytes(List<int> esperado, List<int> recebido) {
  if (esperado.length != recebido.length) return false;
  var diferenca = 0;
  for (var i = 0; i < esperado.length; i++) {
    diferenca |= esperado[i] ^ recebido[i];
  }
  return diferenca == 0;
}
