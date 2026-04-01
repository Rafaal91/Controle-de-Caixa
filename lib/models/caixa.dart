class Caixa {
  final int id;
  final String dataAbertura;
  final String? dataFechamento;
  final double total;
  final bool aberto;

  Caixa({
    required this.id,
    required this.dataAbertura,
    this.dataFechamento,
    required this.total,
    required this.aberto,
  });
}