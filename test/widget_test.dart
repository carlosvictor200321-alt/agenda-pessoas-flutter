import 'package:agenda_pessoas/main.dart' as app;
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
}
