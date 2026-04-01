class Item {
  final String descricao;
  final int quantidade;
  final double valor;

  Item(this.descricao, this.quantidade, this.valor);

  double get total => quantidade * valor;
}