import 'dart:io';

import 'package:agenda_pessoas/dados/banco_pessoa.dart';
import 'package:agenda_pessoas/dados/banco_usuario.dart';
import 'package:agenda_pessoas/dados/conexao.dart';
import 'package:agenda_pessoas/modelos/pessoa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import 'package:sqlite3/sqlite3.dart';

const _contato = Pessoa(
  nome: 'Marina Costa',
  email: 'marina@example.com',
  idade: 32,
  telefone: '(65) 99901-2345',
);

void main() {
  late Directory temporaria;
  late Directory pastaHive;

  setUp(() async {
    temporaria = await Directory.systemTemp.createTemp('pessoas_hive_');
    pastaHive = Directory(path.join(temporaria.path, 'hive'));
  });

  tearDown(() async {
    await Hive.close();
    await temporaria.delete(recursive: true);
  });

  test('Hive persiste o CRUD e preserva o isolamento entre contas', () async {
    var conexao = Conexao(pastaHive: pastaHive);
    final contas = BancoUsuario(conexao);
    var contatos = BancoPessoa(conexao);

    final resultados = await Future.wait(
      ['ana@example.com', ' ANA@EXAMPLE.COM '].map((email) async {
        try {
          await contas.cadastrar(
            nome: 'Ana',
            email: email,
            senha: 'AgendaDemo24',
          );
          return true;
        } on EmailJaCadastrado {
          return false;
        }
      }),
    );
    expect(resultados, unorderedEquals([true, false]));
    await contas.cadastrar(
      nome: 'Ana',
      email: 'outra@example.com',
      senha: 'OutraAgenda24',
    );
    final dona = (await contas.autenticar('ANA@EXAMPLE.COM', 'AgendaDemo24'))!;
    final outra = (await contas.autenticar(
      'outra@example.com',
      'OutraAgenda24',
    ))!;
    await contatos.inserirPessoa(dona.id, _contato);
    final salvo = (await contatos.listarPessoas(dona.id)).single;
    final editado = Pessoa(
      id: salvo.id,
      nome: 'Marina Costa Silva',
      email: salvo.email,
      idade: salvo.idade,
      telefone: salvo.telefone,
    );
    expect(await contatos.listarPessoas(outra.id), isEmpty);
    expect(await contatos.atualizarPessoa(outra.id, editado), isFalse);
    expect(await contatos.excluirPessoa(outra.id, salvo.id!), isFalse);
    expect(await contatos.atualizarPessoa(dona.id, editado), isTrue);

    await Hive.close();
    conexao = Conexao(pastaHive: pastaHive);
    contatos = BancoPessoa(conexao);
    expect((await contatos.listarPessoas(dona.id)).single.nome, editado.nome);
    expect(await contatos.excluirPessoa(dona.id, salvo.id!), isTrue);

    await Hive.close();
    expect(
      await BancoPessoa(Conexao(pastaHive: pastaHive)).listarPessoas(dona.id),
      isEmpty,
    );
  });

  test(
    'importa o SQLite anterior e não reimporta contatos excluídos',
    () async {
      final arquivo = File(path.join(temporaria.path, 'agenda_pessoas.db'));
      final legado = sqlite3.open(arquivo.path);
      try {
        legado.execute('''
        CREATE TABLE usuarios (
          id INTEGER PRIMARY KEY, nome TEXT, email TEXT, senha_hash TEXT,
          senha_sal TEXT
        );
        CREATE TABLE pessoas (
          id INTEGER PRIMARY KEY, usuario_id INTEGER, nome TEXT, email TEXT,
          idade INTEGER, telefone TEXT
        );
      ''');
        legado.execute('INSERT INTO usuarios VALUES (?, ?, ?, ?, ?)', [
          18,
          'Ana',
          'ana@example.com',
          'Js2QVRfvp1RZeBOpymqMR4vyfZ1gB7SqNV4K6B8A58g=',
          'AAECAwQFBgcICQoLDA0ODw==',
        ]);
        legado.execute('INSERT INTO pessoas VALUES (?, ?, ?, ?, ?, ?)', [
          77,
          18,
          _contato.nome,
          _contato.email,
          9007199254740993,
          _contato.telefone,
        ]);
      } finally {
        legado.close();
      }

      final conexao = Conexao(pastaHive: pastaHive, bancoLegado: arquivo);
      final contas = BancoUsuario(conexao);
      final dona = (await contas.autenticar(
        'ana@example.com',
        'AgendaDemo24',
      ))!;
      expect(dona.id, 18);
      await Hive.close();

      final reaberta = Conexao(pastaHive: pastaHive, bancoLegado: arquivo);
      final agenda = BancoPessoa(reaberta);
      final importado = (await agenda.listarPessoas(dona.id)).single;
      expect(importado.id, 77);
      expect(importado.idade, 9007199254740993);
      await agenda.inserirPessoa(dona.id, _contato);
      expect((await agenda.listarPessoas(dona.id)).map((p) => p.id), [77, 78]);
      expect(await agenda.excluirPessoa(dona.id, 77), isTrue);
      await Hive.close();

      final agendaReaberta = BancoPessoa(
        Conexao(pastaHive: pastaHive, bancoLegado: arquivo),
      );
      expect((await agendaReaberta.listarPessoas(dona.id)).single.id, 78);
      expect(await arquivo.exists(), isTrue);
    },
  );
}
