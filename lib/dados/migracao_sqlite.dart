import 'dart:isolate';

import 'package:hive/hive.dart';
import 'package:sqlite3/sqlite3.dart';

typedef _DadosLegados = ({
  Map<int, Map<String, Object?>> usuarios,
  Map<int, Map<String, Object?>> pessoas,
});

Future<void> importarBancoLegado(
  String caminho,
  Box<Map> usuarios,
  Box<Map> pessoas,
) async {
  final dados = await Isolate.run(() => _lerBancoLegado(caminho));
  // As chaves antigas permitem repetir uma importação interrompida.
  await usuarios.putAll(dados.usuarios);
  await pessoas.putAll(dados.pessoas);
  await usuarios.flush();
  await pessoas.flush();
}

_DadosLegados _lerBancoLegado(String caminho) {
  final banco = sqlite3.open(caminho, mode: OpenMode.readOnly);
  try {
    banco.execute('BEGIN');
    final usuarios = banco.select(
      'SELECT id, nome, email, senha_hash, senha_sal FROM usuarios',
    );
    final pessoas = banco.select(
      'SELECT id, usuario_id, nome, email, idade, telefone FROM pessoas',
    );
    banco.execute('COMMIT');
    final contatos = _porId(pessoas);
    for (final contato in contatos.values) {
      contato['idade'] = (contato['idade'] as int).toString();
    }
    return (usuarios: _porId(usuarios), pessoas: contatos);
  } finally {
    banco.close();
  }
}

Map<int, Map<String, Object?>> _porId(ResultSet linhas) => {
  for (final linha in linhas)
    linha['id'] as int: Map<String, Object?>.of(linha)..remove('id'),
};
