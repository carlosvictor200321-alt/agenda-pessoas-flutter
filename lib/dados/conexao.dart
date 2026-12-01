import 'dart:io';

import 'package:hive/hive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

import 'migracao_sqlite.dart';

typedef _Caixas = ({Box<Map> usuarios, Box<Map> pessoas});

class Conexao {
  Conexao({this._pastaHive, this._bancoLegado});

  static const _migracaoConcluida = 'sqlite_v1_importado';
  final Directory? _pastaHive;
  final File? _bancoLegado;
  Future<_Caixas>? _abertura;
  final travaUsuarios = Lock();
  final travaPessoas = Lock();

  Future<Box<Map>> get usuarios async => (await _abrirCaixas()).usuarios;
  Future<Box<Map>> get pessoas async => (await _abrirCaixas()).pessoas;

  Future<_Caixas> _abrirCaixas() => _abertura ??= _abrir();

  Future<_Caixas> _abrir() async {
    try {
      final suporte = _pastaHive ?? await getApplicationSupportDirectory();
      final pasta =
          _pastaHive ??
          Directory(path.join(suporte.path, 'agenda_pessoas_hive'));
      await pasta.create(recursive: true);
      Hive.init(pasta.path);

      final usuarios = await Hive.openBox<Map>('usuarios');
      final pessoas = await Hive.openBox<Map>('pessoas');
      final controle = await Hive.openBox<bool>('controle');

      if (controle.get(_migracaoConcluida) != true) {
        final legado =
            _bancoLegado ??
            (_pastaHive == null ? await _localizarBancoLegado(suporte) : null);
        if (legado != null && await legado.exists()) {
          await importarBancoLegado(legado.path, usuarios, pessoas);
        }
        await controle.put(_migracaoConcluida, true);
        await controle.flush();
      }
      return (usuarios: usuarios, pessoas: pessoas);
    } catch (_) {
      _abertura = null;
      rethrow;
    }
  }

  Future<File?> _localizarBancoLegado(Directory suporte) async {
    const nome = 'agenda_pessoas.db';
    if (Platform.isAndroid) {
      return File(path.join(suporte.parent.path, 'databases', nome));
    }
    if (Platform.isIOS) {
      final documentos = await getApplicationDocumentsDirectory();
      return File(path.join(documentos.path, nome));
    }
    return null;
  }
}
