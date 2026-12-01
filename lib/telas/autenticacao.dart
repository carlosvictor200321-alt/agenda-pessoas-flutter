import 'package:material_ui/material_ui.dart';

import '../dados/banco_usuario.dart';
import '../modelos/usuario.dart';
import '../ui/componentes.dart';
import '../ui/tema.dart';

class TelaAutenticacao extends StatefulWidget {
  const TelaAutenticacao.login({
    super.key,
    required this.banco,
    required Future<void> Function(Usuario) this.aoEntrar,
  }) : cadastro = false,
       emailInicial = '';

  const TelaAutenticacao.cadastro({
    super.key,
    required this.banco,
    required this.emailInicial,
  }) : cadastro = true,
       aoEntrar = null;

  final BancoUsuario banco;
  final bool cadastro;
  final String emailInicial;
  final Future<void> Function(Usuario)? aoEntrar;

  @override
  State<TelaAutenticacao> createState() => _TelaAutenticacaoState();
}

class _TelaAutenticacaoState extends State<TelaAutenticacao> {
  final _formulario = GlobalKey<FormState>();
  final _nome = TextEditingController();
  late final _email = TextEditingController(text: widget.emailInicial);
  final _senha = TextEditingController();
  bool _senhaVisivel = false;
  bool _ocupada = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _abrirCadastro() async {
    FocusScope.of(context).unfocus();
    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => TelaAutenticacao.cadastro(
          banco: widget.banco,
          emailInicial: _email.text.trim(),
        ),
      ),
    );
    if (!mounted || email == null) return;
    _email.text = email;
    _senha.clear();
    mostrarFeedback(context, 'Usuário cadastrado. Faça login para entrar.');
  }

  Future<void> _enviar() async {
    if (_ocupada || !_formulario.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _ocupada = true);
    final email = _email.text.trim();
    final senha = _senha.text;

    try {
      if (widget.cadastro) {
        await widget.banco.cadastrar(
          nome: _nome.text,
          email: email,
          senha: senha,
        );
        if (mounted) Navigator.of(context).pop(email);
      } else {
        final usuario = await widget.banco.autenticar(email, senha);
        if (!mounted) return;
        if (usuario == null) {
          mostrarFeedback(context, 'E-mail ou senha inválidos.');
          return;
        }
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        await widget.aoEntrar!(usuario);
      }
    } on EmailJaCadastrado {
      if (mounted) mostrarFeedback(context, 'Este e-mail já está cadastrado.');
    } catch (_) {
      if (!mounted) return;
      mostrarFeedback(
        context,
        widget.cadastro
            ? 'Não foi possível criar a conta. Tente novamente.'
            : 'Não foi possível entrar. Tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _ocupada = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cadastro = widget.cadastro;

    return PopScope(
      canPop: !_ocupada,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: cadastro ? 0 : 22,
          toolbarHeight: 70,
          title: const MarcaPessoas(),
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
                child: Form(
                  key: _formulario,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PainelDestaque(
                        titulo: cadastro ? 'Criar conta' : 'Entrar',
                        descricao: cadastro ? null : 'Acesse seus contatos.',
                        icone: cadastro
                            ? Icons.person_add_alt_1_rounded
                            : Icons.perm_contact_calendar_outlined,
                      ),
                      const SizedBox(height: 28),
                      if (cadastro) ...[
                        TextFormField(
                          controller: _nome,
                          enabled: !_ocupada,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Seu nome',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (texto) => (texto ?? '').trim().isEmpty
                              ? 'Informe seu nome.'
                              : null,
                        ),
                        const SizedBox(height: 15),
                      ],
                      TextFormField(
                        controller: _email,
                        enabled: !_ocupada,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        validator: validarEmail,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: _senha,
                        enabled: !_ocupada,
                        obscureText: !_senhaVisivel,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _enviar(),
                        decoration: InputDecoration(
                          labelText: 'Senha',
                          helperText: cadastro
                              ? 'Mínimo de 8 caracteres'
                              : null,
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: _ocupada
                                ? null
                                : () => setState(
                                    () => _senhaVisivel = !_senhaVisivel,
                                  ),
                            tooltip: _senhaVisivel
                                ? 'Ocultar senha'
                                : 'Mostrar senha',
                            icon: Icon(
                              _senhaVisivel
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        validator: (texto) {
                          if ((texto ?? '').trim().isEmpty) {
                            return 'Informe a senha.';
                          }
                          if (cadastro && texto!.characters.length < 8) {
                            return 'Use pelo menos 8 caracteres.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 21),
                      FilledButton(
                        onPressed: _ocupada ? null : _enviar,
                        child: _ocupada
                            ? const SizedBox.square(
                                dimension: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.3,
                                  semanticsLabel: 'Aguarde',
                                ),
                              )
                            : Text(cadastro ? 'Cadastrar' : 'Entrar'),
                      ),
                      if (!cadastro) ...[
                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: _ocupada ? null : _abrirCadastro,
                          child: const Text(
                            'Cadastrar novo usuário',
                            style: TextStyle(
                              color: verde,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
