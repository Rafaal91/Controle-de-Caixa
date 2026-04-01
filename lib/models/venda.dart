import 'item.dart';

class Venda {
  final String cliente;
  final List<Item> itens;
  final double total;

  Venda(this.cliente, this.itens, this.total);
}