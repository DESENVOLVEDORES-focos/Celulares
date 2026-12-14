class ProjetoSupabase {
  final String nome;
  final String projetoId;
  final String apiKey;
  final List<String> buckets;

  const ProjetoSupabase({
    required this.nome,
    required this.projetoId,
    required this.apiKey,
    required this.buckets,
  });
}

const projetos = <ProjetoSupabase>[
  // ============================================================
  // PROJETO 1 — letraA2
  // ============================================================
  ProjetoSupabase(
    nome: 'letraA2',
    projetoId: 'xtkzuopbqmmgcavmcfsy',
    apiKey:
        'sb_publishable_29r_uP53xBX3Jous22vJRA_poV6RL3E',
    buckets: [
      'letraA2',
    ],
  ),

  // ============================================================
  // PROJETO 2 — LetraB
  // ============================================================
  ProjetoSupabase(
    nome: 'LetraB',
    projetoId: 'ngduvqkciaoceqoilhon',
    apiKey:
        'sb_publishable_q2oH21WCC6mAqi6CZUyC3A_1m7H8iki',
    buckets: [
      'LetraB',
    ],
  ),
];

void main() {
  print('');
  print('=====================================');
  print('       CONFIGURACAO DOS BUCKETS');
  print('=====================================');
  print('');

  for (final projeto in projetos) {
    print('PROJETO: ${projeto.nome}');
    print('ID: ${projeto.projetoId}');

    for (final bucket in projeto.buckets) {
      print('  BUCKET: $bucket');
    }

    print('');
  }

  print('Projetos configurados: ${projetos.length}');
  print('');
}