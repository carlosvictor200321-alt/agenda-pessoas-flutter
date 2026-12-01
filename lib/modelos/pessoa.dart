class Pessoa {
  const Pessoa({
    this.id,
    required this.nome,
    required this.email,
    required this.idade,
    required this.telefone,
  });

  final int? id;
  final String nome;
  final String email;
  final int idade;
  final String telefone;

  factory Pessoa.fromMap(Map<String, Object?> dados) => Pessoa(
    id: dados['id'] as int,
    nome: dados['nome'] as String,
    email: dados['email'] as String,
    idade: dados['idade'] as int,
    telefone: dados['telefone'] as String,
  );

  Map<String, Object?> toMap() => {
    'nome': nome,
    'email': email,
    'idade': idade,
    'telefone': telefone,
  };
}
