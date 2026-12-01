import 'package:material_ui/material_ui.dart';

import 'tema.dart';

class MarcaPessoas extends StatelessWidget {
  const MarcaPessoas({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: verde,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.people_alt_rounded, color: folha, size: 22),
        ),
        const SizedBox(width: 11),
        const Text(
          'Pessoas',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.65,
          ),
        ),
      ],
    );
  }
}

class PainelDestaque extends StatelessWidget {
  const PainelDestaque({
    super.key,
    required this.titulo,
    this.descricao,
    required this.icone,
    this.altura = 152,
  });

  final String titulo;
  final String? descricao;
  final IconData icone;
  final double altura;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: altura),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF123A2D), Color(0xFF24624A)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            right: -37,
            bottom: -53,
            child: ExcludeSemantics(
              child: Container(
                width: 192,
                height: 192,
                decoration: const BoxDecoration(
                  color: Color(0x1948BA82),
                  shape: BoxShape.circle,
                ),
                alignment: const Alignment(-0.16, -0.22),
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: const Color(0x19D7F195),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x42E1F49A)),
                  ),
                  child: Icon(icone, color: folha, size: 41),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 22, 102, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: superficie,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.08,
                    ),
                  ),
                ),
                if (descricao case final mensagem?) ...[
                  const SizedBox(height: 9),
                  Text(
                    mensagem,
                    style: const TextStyle(
                      color: Color(0xFFE3EEE5),
                      fontSize: 15,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void mostrarFeedback(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}

String? validarEmail(String? entrada) {
  final email = entrada?.trim() ?? '';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Informe um e-mail válido.';
  }
  return null;
}
