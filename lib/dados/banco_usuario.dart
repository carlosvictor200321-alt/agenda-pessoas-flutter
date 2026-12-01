import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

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
    final emailNormalizado = email.trim().toLowerCase();
    final caixa = await _conexao.usuarios;
    await _conexao.travaUsuarios.synchronized(() async {
      if (caixa.values.any((usuario) => usuario['email'] == emailNormalizado)) {
        throw const EmailJaCadastrado();
      }

      final sorteio = Random.secure();
      final sal = List<int>.generate(16, (_) => sorteio.nextInt(256));
      final hash = await _derivarSenha(senha, sal);
      await caixa.add({
        'nome': nome.trim(),
        'email': emailNormalizado,
        'senha_hash': base64Encode(hash),
        'senha_sal': base64Encode(sal),
      });
    });
  }

  Future<Usuario?> autenticar(String email, String senha) async {
    final emailNormalizado = email.trim().toLowerCase();
    final caixa = await _conexao.usuarios;
    final usuarios = await _conexao.travaUsuarios.synchronized(caixa.toMap);
    for (final entrada in usuarios.entries) {
      final registro = entrada.value;
      if (registro['email'] != emailNormalizado) continue;
      final esperado = base64Decode(registro['senha_hash'] as String);
      final sal = base64Decode(registro['senha_sal'] as String);
      final recebido = await _derivarSenha(senha, sal);
      if (!_compararBytes(esperado, recebido)) return null;

      return Usuario(id: entrada.key as int, nome: registro['nome'] as String);
    }
    return null;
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
