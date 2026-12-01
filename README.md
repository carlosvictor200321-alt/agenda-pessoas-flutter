# Pessoas

Aplicativo Flutter de agenda privada. As contas e os contatos são armazenados no Hive do dispositivo.

## Demonstração

[Baixar o vídeo de demonstração (.mp4)](https://github.com/carlosvictor200321-alt/agenda-pessoas-flutter/releases/latest/download/Pessoas-Demonstracao.mp4)

O vídeo mostra o cadastro da conta, o login, a navegação pelo menu lateral e o cadastro, a edição e a exclusão de um contato por deslize.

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
3. Abra o menu lateral e selecione **Adicionar pessoa** ou toque em **Adicionar** na Home. Preencha nome, e-mail, idade e telefone.
4. Toque no contato para editar os dados e selecione **Salvar alterações**.
5. Deslize um contato para a esquerda e confirme em **Excluir**. O aplicativo atualiza a lista após a exclusão no banco.
6. No menu lateral, use **Meus contatos** para voltar à lista ou **Sair da conta** para encerrar a sessão.

## Dados da versão anterior

Ao abrir a agenda pela primeira vez após atualizar da versão 1.0, o aplicativo importa as contas e os contatos do SQLite antigo para o Hive. As contas mantêm a senha e a lista de contatos.

## Organização do código

- `lib/dados/conexao.dart` abre as caixas `usuarios` e `pessoas` do Hive.
- `lib/dados/migracao_sqlite.dart` lê o banco SQLite anterior durante a importação para o Hive.
- `lib/dados/banco_usuario.dart` cadastra e autentica contas. O e-mail é único e a senha é armazenada como hash PBKDF2 com salt individual.
- `lib/dados/banco_pessoa.dart` executa o CRUD. A listagem, a edição e a exclusão filtram pelo identificador da conta autenticada.
- `lib/dados/sessao.dart` usa o pacote SharedPreferences somente para gravar o nome no login, lê-lo na Home e removê-lo ao sair. O identificador da conta fica em memória e o aplicativo pede login ao ser reiniciado.
- `lib/telas/` contém o menu lateral `Drawer`, os formulários, a lista com `Dismissible` e as mensagens de retorno.

## Documentação consultada

- [Hive](https://pub.dev/packages/hive)
- [Drawer](https://pub.dev/documentation/material_ui/latest/material_ui/Drawer-class.html)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [Material UI para Flutter](https://pub.dev/packages/material_ui)
