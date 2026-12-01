import 'package:material_ui/material_ui.dart';

import '../dados/banco_pessoa.dart';
import '../dados/sessao.dart';
import '../modelos/pessoa.dart';
import '../ui/componentes.dart';
import '../ui/tema.dart';
import 'formulario_pessoa.dart';

class TelaHome extends StatefulWidget {
  const TelaHome({
    super.key,
    required this.usuarioId,
    required this.banco,
    required this.sessao,
    required this.aoSair,
  });

  final int usuarioId;
  final BancoPessoa banco;
  final Sessao sessao;
  final Future<void> Function() aoSair;

  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  String? _nome;
  List<Pessoa> _pessoas = [];
  bool _carregando = true;
  bool _falhaAoCarregar = false;
  bool _saindo = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _falhaAoCarregar = false;
    });

    try {
      final nome = await widget.sessao.lerNome();
      final pessoas = await widget.banco.listarPessoas(widget.usuarioId);
      if (!mounted) return;
      setState(() {
        _nome = nome;
        _pessoas = pessoas;
      });
    } catch (_) {
      if (mounted) setState(() => _falhaAoCarregar = true);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _sair() async {
    if (_saindo) return;
    setState(() => _saindo = true);
    try {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      await widget.aoSair();
    } catch (_) {
      if (mounted) {
        mostrarFeedback(context, 'Não foi possível sair. Tente novamente.');
      }
    } finally {
      if (mounted) setState(() => _saindo = false);
    }
  }

  Future<void> _abrirFormulario([Pessoa? pessoa]) async {
    final salvou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TelaFormularioPessoa(
          banco: widget.banco,
          usuarioId: widget.usuarioId,
          pessoa: pessoa,
        ),
      ),
    );
    if (!mounted || salvou != true) return;

    mostrarFeedback(
      context,
      pessoa == null ? 'Contato salvo.' : 'Contato atualizado.',
    );
    await _carregar();
  }

  Future<bool> _confirmarExclusao(Pessoa pessoa) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, color: vermelho),
        title: const Text('Excluir contato?'),
        content: Text('Excluir ${pessoa.nome} da sua agenda?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: vermelho,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirmou != true) return false;

    try {
      final excluiu = await widget.banco.excluirPessoa(
        widget.usuarioId,
        pessoa.id!,
      );
      if (mounted && excluiu) return true;
    } catch (_) {
      // O cartão volta à posição inicial se a gravação falhar.
    }
    if (mounted) {
      mostrarFeedback(context, 'Não foi possível excluir. Tente novamente.');
    }
    return false;
  }

  Drawer _menu(String? nome, {required bool podeAdicionar}) {
    return Drawer(
      backgroundColor: papel,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const MarcaPessoas(),
                  if (nome != null) ...[
                    const SizedBox(height: 15),
                    Text(
                      nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: tintaSuave,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.contacts_outlined),
              title: const Text('Meus contatos'),
              selected: true,
              selectedTileColor: menta,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onTap: () => Navigator.of(context).pop(),
            ),
            ListTile(
              enabled: podeAdicionar,
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: const Text('Adicionar pessoa'),
              onTap: podeAdicionar
                  ? () {
                      Navigator.of(context).pop();
                      _abrirFormulario();
                    }
                  : null,
            ),
            const Divider(height: 20),
            ListTile(
              enabled: !_saindo,
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Sair da conta'),
              onTap: _saindo
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      _sair();
                    },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nome = _nome;
    final total = _pessoas.length;
    final podeAdicionar = !_saindo && !_carregando && !_falhaAoCarregar;

    return Scaffold(
      drawer: _menu(nome, podeAdicionar: podeAdicionar),
      appBar: AppBar(
        titleSpacing: 4,
        toolbarHeight: 70,
        title: const MarcaPessoas(),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PainelDestaque(
                          titulo: nome == null ? 'Olá!' : 'Olá, $nome!',
                          descricao: 'Sua agenda pessoal',
                          icone: Icons.contacts_outlined,
                          altura: 142,
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Meus contatos',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.65,
                                ),
                              ),
                            ),
                            if (!_carregando && !_falhaAoCarregar)
                              Semantics(
                                label:
                                    '$total ${total == 1 ? 'contato' : 'contatos'}',
                                excludeSemantics: true,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: menta,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$total',
                                    style: const TextStyle(
                                      color: verde,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (!_carregando && !_falhaAoCarregar && total > 0)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: Text(
                              'Deslize um contato para a esquerda para excluir.',
                              style: TextStyle(color: tintaSuave, fontSize: 13),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_carregando)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(36),
                      child: Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Carregando contatos',
                        ),
                      ),
                    ),
                  )
                else if (_falhaAoCarregar || total == 0)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
                    sliver: SliverToBoxAdapter(
                      child: _EstadoLista(
                        falha: _falhaAoCarregar,
                        tentarNovamente: _carregar,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
                    sliver: SliverList.separated(
                      itemCount: total,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, indice) {
                        final pessoa = _pessoas[indice];
                        return Dismissible(
                          key: ValueKey(pessoa.id),
                          direction: _saindo
                              ? DismissDirection.none
                              : DismissDirection.endToStart,
                          background: Container(
                            padding: const EdgeInsets.only(right: 18),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: vermelho,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.delete_outline, color: superficie),
                                SizedBox(width: 8),
                                Text(
                                  'Excluir',
                                  style: TextStyle(color: superficie),
                                ),
                              ],
                            ),
                          ),
                          confirmDismiss: (_) => _confirmarExclusao(pessoa),
                          onDismissed: (_) {
                            setState(
                              () => _pessoas.removeWhere(
                                (item) => item.id == pessoa.id,
                              ),
                            );
                            mostrarFeedback(context, 'Contato excluído.');
                          },
                          child: _CartaoPessoa(
                            pessoa: pessoa,
                            aoTocar: _saindo
                                ? null
                                : () => _abrirFormulario(pessoa),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: podeAdicionar
          ? FloatingActionButton.extended(
              onPressed: _abrirFormulario,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Adicionar'),
            )
          : null,
    );
  }
}

class _CartaoPessoa extends StatelessWidget {
  const _CartaoPessoa({required this.pessoa, required this.aoTocar});

  final Pessoa pessoa;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final partes = pessoa.nome.trim().split(RegExp(r'\s+'));
    final inicial = partes.first.characters.first;
    final sobrenome = partes.length > 1 ? partes.last.characters.first : '';

    return Material(
      color: superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: borda),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: menta,
          foregroundColor: verde,
          child: ExcludeSemantics(
            child: Text(
              '$inicial$sobrenome'.toUpperCase(),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        title: Text(
          pessoa.nome,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          pessoa.telefone,
          style: const TextStyle(color: tintaSuave),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: tintaSuave),
        onTap: aoTocar,
      ),
    );
  }
}

class _EstadoLista extends StatelessWidget {
  const _EstadoLista({required this.falha, required this.tentarNovamente});

  final bool falha;
  final VoidCallback tentarNovamente;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 29, horizontal: 16),
      decoration: BoxDecoration(
        color: superficie,
        border: Border.all(color: borda),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: menta,
            foregroundColor: verde,
            child: Icon(
              falha ? Icons.sync_problem : Icons.person_outline,
              size: 27,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            falha
                ? 'Não deu para carregar os contatos.'
                : 'Nenhum contato ainda',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          if (falha)
            TextButton(
              onPressed: tentarNovamente,
              child: const Text('Tentar novamente'),
            )
          else
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Toque em Adicionar para criar o primeiro.',
                textAlign: TextAlign.center,
                style: TextStyle(color: tintaSuave),
              ),
            ),
        ],
      ),
    );
  }
}
