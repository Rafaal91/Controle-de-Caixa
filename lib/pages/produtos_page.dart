import 'package:flutter/material.dart';
import '../database/db.dart';
import '../models/produto.dart';

class ProdutosPage extends StatefulWidget {
  @override
  _ProdutosPageState createState() => _ProdutosPageState();
}

class _ProdutosPageState extends State<ProdutosPage> {
  List<Produto> produtos = [];
  TextEditingController nomeController = TextEditingController();
  TextEditingController precoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    carregarProdutos();
  }

  Future<void> carregarProdutos() async {
    final db = await DB().database;
    final result = await db.query('produtos');

    setState(() {
      produtos = result.map((p) => Produto(
        p['nome'] as String,
        (p['preco'] as num).toDouble(),
      )).toList();
    });
  }

  Future<void> adicionarProduto() async {
    final nome = nomeController.text;
    final preco = double.tryParse(precoController.text) ?? 0;

    if (nome.isEmpty || preco <= 0) return;

    final db = await DB().database;
    await db.insert('produtos', {'nome': nome, 'preco': preco});
    nomeController.clear();
    precoController.clear();
    carregarProdutos();
  }

  Future<void> removerProduto(String nome) async {
    final db = await DB().database;
    await db.delete('produtos', where: 'nome = ?', whereArgs: [nome]);
    carregarProdutos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Produtos")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nomeController,
              decoration: InputDecoration(labelText: "Nome"),
            ),
            TextField(
              controller: precoController,
              decoration: InputDecoration(labelText: "Preço"),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: adicionarProduto,
              child: Text("Adicionar Produto"),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: produtos.length,
                itemBuilder: (context, index) {
                  final p = produtos[index];
                  return ListTile(
                    title: Text(p.nome),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("R\$ ${p.preco.toStringAsFixed(2)}"),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => removerProduto(p.nome),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}