import '../modelos/pessoa.dart';
import 'conexao.dart';

class BancoPessoa {
  BancoPessoa(this._conexao);

  final Conexao _conexao;

  Future<void> inserirPessoa(int usuarioId, Pessoa pessoa) async {
    final db = await _conexao.abrirConexao();
    await db.insert('pessoas', {...pessoa.toMap(), 'usuario_id': usuarioId});
  }

  Future<List<Pessoa>> listarPessoas(int usuarioId) async {
    final db = await _conexao.abrirConexao();
    final dados = await db.query(
      'pessoas',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'nome COLLATE NOCASE, id',
    );
    return dados.map(Pessoa.fromMap).toList();
  }

  Future<bool> atualizarPessoa(int usuarioId, Pessoa pessoa) async {
    final id = pessoa.id;
    if (id == null) return false;

    final db = await _conexao.abrirConexao();
    final linhas = await db.update(
      'pessoas',
      pessoa.toMap(),
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [id, usuarioId],
    );
    return linhas == 1;
  }

  Future<bool> excluirPessoa(int usuarioId, int pessoaId) async {
    final db = await _conexao.abrirConexao();
    final linhas = await db.delete(
      'pessoas',
      where: 'id = ? AND usuario_id = ?',
      whereArgs: [pessoaId, usuarioId],
    );
    return linhas == 1;
  }
}
