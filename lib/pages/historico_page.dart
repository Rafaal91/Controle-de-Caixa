import 'package:flutter/material.dart';
import '../database/db.dart';
import '../models/venda.dart';
import '../models/item.dart';

class HistoricoPage extends StatefulWidget {
  @override
  _HistoricoPageState createState() => _HistoricoPageState();
}

class _HistoricoPageState extends State<HistoricoPage> {
  List<Venda> vendas = [];

  @override
  void initState() {
    super.initState();
    carregarVendas();
  }

  Future<void> carregarVendas() async {
    final db = await DB().database;
    final result = await db.query('vendas');

    List<Venda> listaVendas = [];

    for (var v in result) {
      final vendaId = v['id'] as int;

      // Busca itens da venda
      final itensResult = await db.query('itens', where: 'venda_id = ?', whereArgs: [vendaId]);

      List<Item> itens = itensResult.map((i) => Item(
        i['descricao'] as String,
        i['quantidade'] as int,
        (i['valor'] as num).toDouble(),
      )).toList();

      listaVendas.add(Venda(
        v['cliente'] as String,
        itens,
        (v['total'] as num).toDouble(),
      ));
    }

    setState(() => vendas = listaVendas);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Histórico de Vendas")),
      body: vendas.isEmpty
          ? Center(child: Text("Nenhuma venda registrada"))
          : ListView.builder(
              itemCount: vendas.length,
              itemBuilder: (context, index) {
                final v = vendas[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ExpansionTile(
                    title: Text(v.cliente),
                    subtitle: Text("Total: R\$ ${v.total.toStringAsFixed(2)}"),
                    children: v.itens.map((item) {
                      return ListTile(
                        title: Text(item.descricao),
                        trailing: Text("${item.quantidade}x - R\$ ${item.total.toStringAsFixed(2)}"),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
    );
  }
}