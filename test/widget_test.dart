import 'package:agenda_pessoas/dados/banco_pessoa.dart';
import 'package:agenda_pessoas/dados/conexao.dart';
import 'package:agenda_pessoas/dados/sessao.dart';
import 'package:agenda_pessoas/main.dart' as app;
import 'package:agenda_pessoas/modelos/pessoa.dart';
import 'package:agenda_pessoas/telas/home.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('o login valida os campos vazios', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(find.text('Informe a senha.'), findsOneWidget);
  });

  testWidgets('o login abre o cadastro e preserva o e-mail ao voltar', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'ana@example.com');
    await tester.tap(find.text('Cadastrar novo usuário'));
    await tester.pumpAndSettle();

    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Seu nome'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    expect(find.text('ana@example.com'), findsOneWidget);
  });

  testWidgets('o Drawer abre o cadastro e encerra a sessão', (tester) async {
    var saiu = false;
    await tester.pumpWidget(
      MaterialApp(
        home: TelaHome(
          usuarioId: 1,
          banco: _AgendaVazia(),
          sessao: _SessaoTeste(),
          aoSair: () async {
            saiu = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta'), findsOneWidget);
    await tester.tap(find.text('Adicionar pessoa'));
    await tester.pumpAndSettle();
    expect(find.text('Salvar pessoa'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    expect(saiu, isTrue);
  });
}

class _AgendaVazia extends BancoPessoa {
  _AgendaVazia() : super(Conexao());

  @override
  Future<List<Pessoa>> listarPessoas(int usuarioId) async => [];
}

class _SessaoTeste extends Sessao {
  @override
  Future<String?> lerNome() async => 'Ana';
}
