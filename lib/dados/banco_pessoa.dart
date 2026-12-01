import '../modelos/pessoa.dart';
import 'conexao.dart';

class BancoPessoa {
  BancoPessoa(this._conexao);

  final Conexao _conexao;

  Future<void> inserirPessoa(int usuarioId, Pessoa pessoa) async {
    final usuarios = await _conexao.usuarios;
    final contaExiste = await _conexao.travaUsuarios.synchronized(
      () => usuarios.containsKey(usuarioId),
    );
    if (!contaExiste) throw StateError('Conta indisponível.');

    final caixa = await _conexao.pessoas;
    final dados = _dadosDaPessoa(usuarioId, pessoa);
    await _conexao.travaPessoas.synchronized(() => caixa.add(dados));
  }

  Future<List<Pessoa>> listarPessoas(int usuarioId) async {
    final caixa = await _conexao.pessoas;
    final dados = await _conexao.travaPessoas.synchronized(caixa.toMap);
    final contatos = [
      for (final entrada in dados.entries)
        if (entrada.value['usuario_id'] == usuarioId)
          Pessoa.fromMap({
            ...Map<String, Object?>.from(entrada.value),
            'id': entrada.key,
            'idade': int.parse(entrada.value['idade'] as String),
          }),
    ];
    contatos.sort((a, b) {
      final porNome = a.nome.toLowerCase().compareTo(b.nome.toLowerCase());
      return porNome != 0 ? porNome : a.id!.compareTo(b.id!);
    });
    return contatos;
  }

  Future<bool> atualizarPessoa(int usuarioId, Pessoa pessoa) async {
    final id = pessoa.id;
    if (id == null) return false;

    final caixa = await _conexao.pessoas;
    return _conexao.travaPessoas.synchronized(() async {
      if (caixa.get(id)?['usuario_id'] != usuarioId) return false;
      await caixa.put(id, _dadosDaPessoa(usuarioId, pessoa));
      return true;
    });
  }

  Future<bool> excluirPessoa(int usuarioId, int pessoaId) async {
    final caixa = await _conexao.pessoas;
    return _conexao.travaPessoas.synchronized(() async {
      if (caixa.get(pessoaId)?['usuario_id'] != usuarioId) return false;
      await caixa.delete(pessoaId);
      return true;
    });
  }

  Map<String, Object?> _dadosDaPessoa(int usuarioId, Pessoa pessoa) {
    if (pessoa.idade < 0) {
      throw ArgumentError.value(pessoa.idade, 'idade', 'Idade inválida.');
    }
    // O Hive 2 representa inteiros em ponto flutuante no arquivo.
    return {
      ...pessoa.toMap(),
      'usuario_id': usuarioId,
      'idade': pessoa.idade.toString(),
    };
  }
}
