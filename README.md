# Pessoas

Aplicativo Flutter de agenda privada. Cada conta tem sua própria lista de contatos no SQLite do dispositivo.

## Demonstração

[Baixar o vídeo de demonstração (.mp4, 36 segundos)](https://github.com/carlosvictor200321-alt/agenda-pessoas-flutter/releases/download/v1.0.0/Pessoas-Demonstracao.mp4)

O vídeo de 36 segundos mostra a criação da conta, o login e o cadastro, a edição e a exclusão de um contato por deslize.

## Executar

Requer Flutter 3.50 ou superior e um dispositivo ou emulador Android. Para iOS, use macOS com Xcode e selecione um aparelho ou simulador iOS.

```sh
flutter pub get
flutter run
```

Para verificar o código e executar os testes de widgets:

```sh
flutter analyze
flutter test
```

## Fluxo

1. Selecione **Cadastrar novo usuário** e informe nome, e-mail e senha.
2. Volte ao login e entre com o e-mail e a senha cadastrados. A Home mostra o nome da sessão.
3. Toque em **Adicionar** e preencha nome, e-mail, idade e telefone. Após salvar, o contato entra na lista.
4. Toque no contato para editar os dados e selecione **Salvar alterações**.
5. Deslize um contato para a esquerda e confirme em **Excluir**. O aplicativo atualiza a lista após a exclusão no banco.
6. Use **Sair da conta** no topo para encerrar a sessão. As contas e os contatos cadastrados ficam disponíveis no próximo login.

## Organização do código

- `lib/dados/conexao.dart` abre o SQLite e cria as tabelas `usuarios` e `pessoas` no `onCreate`.
- `lib/dados/banco_usuario.dart` cadastra e autentica contas. O e-mail é único e a senha é armazenada como hash PBKDF2 com salt individual.
- `lib/dados/banco_pessoa.dart` executa o CRUD. A listagem, a edição e a exclusão filtram pelo identificador da conta autenticada.
- `lib/dados/sessao.dart` usa o pacote SharedPreferences somente para gravar o nome no login, lê-lo na Home e removê-lo ao sair. O identificador da conta fica em memória e o aplicativo pede login ao ser reiniciado.
- `lib/telas/` contém a navegação, os formulários, a lista com `Dismissible` e as mensagens de retorno.

## Documentação consultada

- [sqflite](https://pub.dev/packages/sqflite)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [Material UI para Flutter](https://pub.dev/packages/material_ui)
