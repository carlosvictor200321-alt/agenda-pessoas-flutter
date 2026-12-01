import 'package:shared_preferences/shared_preferences.dart';

class Sessao {
  static const _chaveNome = 'sessao.nome';
  late final _preferencias = SharedPreferencesAsync();

  Future<void> iniciar(String nome) =>
      _preferencias.setString(_chaveNome, nome);

  Future<String?> lerNome() => _preferencias.getString(_chaveNome);

  Future<void> encerrar() => _preferencias.remove(_chaveNome);
}
