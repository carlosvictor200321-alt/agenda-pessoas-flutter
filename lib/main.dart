import 'package:material_ui/material_ui.dart';

import 'dados/banco_pessoa.dart';
import 'dados/banco_usuario.dart';
import 'dados/conexao.dart';
import 'dados/sessao.dart';
import 'modelos/usuario.dart';
import 'telas/autenticacao.dart';
import 'telas/home.dart';
import 'ui/tema.dart';

void main() {
  final conexao = Conexao();
  runApp(
    PessoasApp(
      bancoUsuario: BancoUsuario(conexao),
      bancoPessoa: BancoPessoa(conexao),
      sessao: Sessao(),
    ),
  );
}

class PessoasApp extends StatefulWidget {
  const PessoasApp({
    super.key,
    required this.bancoUsuario,
    required this.bancoPessoa,
    required this.sessao,
  });

  final BancoUsuario bancoUsuario;
  final BancoPessoa bancoPessoa;
  final Sessao sessao;

  @override
  State<PessoasApp> createState() => _PessoasAppState();
}

class _PessoasAppState extends State<PessoasApp> {
  final _usuarioId = ValueNotifier<int?>(null);

  @override
  void dispose() {
    _usuarioId.dispose();
    super.dispose();
  }

  Future<void> _entrar(Usuario usuario) async {
    await widget.sessao.iniciar(usuario.nome);
    if (mounted) _usuarioId.value = usuario.id;
  }

  Future<void> _sair() async {
    await widget.sessao.encerrar();
    if (mounted) _usuarioId.value = null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pessoas',
      debugShowCheckedModeBanner: false,
      theme: temaPessoas,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: ValueListenableBuilder<int?>(
        valueListenable: _usuarioId,
        builder: (context, usuarioId, _) => usuarioId == null
            ? TelaAutenticacao.login(
                banco: widget.bancoUsuario,
                aoEntrar: _entrar,
              )
            : TelaHome(
                key: ValueKey(usuarioId),
                usuarioId: usuarioId,
                banco: widget.bancoPessoa,
                sessao: widget.sessao,
                aoSair: _sair,
              ),
      ),
    );
  }
}
