import 'package:material_ui/material_ui.dart';

import '../dados/banco_pessoa.dart';
import '../modelos/pessoa.dart';
import '../ui/componentes.dart';

class TelaFormularioPessoa extends StatefulWidget {
  const TelaFormularioPessoa({
    super.key,
    required this.banco,
    required this.usuarioId,
    this.pessoa,
  });

  final BancoPessoa banco;
  final int usuarioId;
  final Pessoa? pessoa;

  @override
  State<TelaFormularioPessoa> createState() => _TelaFormularioPessoaState();
}

class _TelaFormularioPessoaState extends State<TelaFormularioPessoa> {
  final _formulario = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.pessoa?.nome);
  late final _email = TextEditingController(text: widget.pessoa?.email);
  late final _idade = TextEditingController(
    text: widget.pessoa?.idade.toString(),
  );
  late final _telefone = TextEditingController(text: widget.pessoa?.telefone);
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _idade.dispose();
    _telefone.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_salvando || !_formulario.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _salvando = true);
    final pessoa = Pessoa(
      id: widget.pessoa?.id,
      nome: _nome.text.trim(),
      email: _email.text.trim(),
      idade: int.parse(_idade.text.trim(), radix: 10),
      telefone: _telefone.text.trim(),
    );

    try {
      if (pessoa.id == null) {
        await widget.banco.inserirPessoa(widget.usuarioId, pessoa);
      } else {
        final atualizou = await widget.banco.atualizarPessoa(
          widget.usuarioId,
          pessoa,
        );
        if (!atualizou) {
          if (mounted) mostrarFeedback(context, 'Contato indisponível.');
          return;
        }
      }

      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        mostrarFeedback(context, 'Não foi possível salvar. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.pessoa != null;

    return PopScope(
      canPop: !_salvando,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PainelDestaque(
                        titulo: editando ? 'Editar pessoa' : 'Adicionar pessoa',
                        icone: editando
                            ? Icons.edit_note_rounded
                            : Icons.person_add_alt_1_rounded,
                        altura: 122,
                      ),
                      const SizedBox(height: 23),
                      TextFormField(
                        controller: _nome,
                        enabled: !_salvando,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nome',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (texto) => (texto ?? '').trim().isEmpty
                            ? 'Informe o nome.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _email,
                        enabled: !_salvando,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        validator: validarEmail,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _idade,
                        enabled: !_salvando,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Idade',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        validator: (texto) {
                          final idade = int.tryParse(
                            (texto ?? '').trim(),
                            radix: 10,
                          );
                          return idade == null || idade < 0
                              ? 'Informe uma idade válida.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _telefone,
                        enabled: !_salvando,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _salvar(),
                        decoration: const InputDecoration(
                          labelText: 'Telefone',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (texto) => (texto ?? '').trim().isEmpty
                            ? 'Informe o telefone.'
                            : null,
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: _salvando ? null : _salvar,
                        child: _salvando
                            ? const SizedBox.square(
                                dimension: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.3,
                                  semanticsLabel: 'Salvando contato',
                                ),
                              )
                            : Text(
                                editando
                                    ? 'Salvar alterações'
                                    : 'Salvar pessoa',
                              ),
                      ),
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
