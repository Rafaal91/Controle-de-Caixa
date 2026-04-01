import 'package:flutter/material.dart';
import 'models/item.dart';
import 'models/venda.dart';
import 'models/produto.dart';
import 'models/caixa.dart';
import 'database/db.dart';
import 'pages/historico_page.dart';
import 'pages/produtos_page.dart';
import 'pages/historico_caixas_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: CaixaPage(), debugShowCheckedModeBanner: false);
  }
}

class CaixaPage extends StatefulWidget {
  @override
  _CaixaPageState createState() => _CaixaPageState();
}

class _CaixaPageState extends State<CaixaPage> {
  List<Item> itens = [];
  List<Venda> vendasDoDia = [];
  List<Produto> produtos = [];

  Produto? produtoSelecionado;
  int quantidade = 1;

  Caixa? caixaAtual;

  TextEditingController cliente = TextEditingController();

  double get totalAtual => itens.fold(0, (sum, item) => sum + item.total);

  @override
  void initState() {
    super.initState();
    carregarProdutos();
    carregarCaixa();
    carregarVendas();
  }

  // ================= BANCO =================

  Future<void> carregarVendas() async {
    if (caixaAtual == null) return;
    final db = await DB().database;
    final result = await db.query(
      'vendas',
      where: 'caixa_id = ?',
      whereArgs: [caixaAtual!.id],
    );

    List<Venda> listaVendas = [];

    for (var v in result) {
      final vendaId = v['id'] as int;
      final itensResult = await db.query(
        'itens',
        where: 'venda_id = ?',
        whereArgs: [vendaId],
      );

      List<Item> itensVenda = itensResult
          .map(
            (i) => Item(
              i['descricao'] as String,
              i['quantidade'] as int,
              (i['valor'] as num).toDouble(),
            ),
          )
          .toList();

      listaVendas.add(
        Venda(
          v['cliente'] as String,
          itensVenda,
          (v['total'] as num).toDouble(),
        ),
      );
    }

    setState(() {
      vendasDoDia = listaVendas;
    });
  }

  Future<void> carregarProdutos() async {
    final db = await DB().database;
    final result = await db.query('produtos');

    setState(() {
      produtos = result
          .map(
            (p) => Produto(p['nome'] as String, (p['preco'] as num).toDouble()),
          )
          .toList();

      // Se o produto selecionado não estiver na lista, limpa
      if (produtoSelecionado != null &&
          !produtos.any((p) => p.nome == produtoSelecionado!.nome)) {
        produtoSelecionado = null;
      }
    });
  }

  Future<void> salvarVenda(double totalVenda) async {
    if (caixaAtual == null) return;

    final db = await DB().database;

    int vendaId = await db.insert('vendas', {
      'cliente': cliente.text,
      'total': totalVenda,
      'caixa_id': caixaAtual!.id,
    });

    for (var item in itens) {
      await db.insert('itens', {
        'descricao': item.descricao,
        'quantidade': item.quantidade,
        'valor': item.valor,
        'venda_id': vendaId,
      });
    }
  }

  Future<void> carregarCaixa() async {
    final db = await DB().database;
    final result = await db.query(
      'caixas',
      where: 'aberto = ?',
      whereArgs: [1],
    );

    if (result.isNotEmpty) {
      final c = result.first;
      setState(() {
        caixaAtual = Caixa(
          id: c['id'] as int,
          dataAbertura: c['data_abertura'] as String,
          dataFechamento: c['data_fechamento'] as String?,
          total: (c['total'] as num).toDouble(),
          aberto: true,
        );
      });
    }
  }

  Future<void> abrirCaixa() async {
    final db = await DB().database;
    int id = await db.insert('caixas', {
      'data_abertura': DateTime.now().toIso8601String(),
      'data_fechamento': null,
      'total': 0,
      'aberto': 1,
    });

    setState(() {
      caixaAtual = Caixa(
        id: id,
        dataAbertura: DateTime.now().toIso8601String(),
        dataFechamento: null,
        total: 0,
        aberto: true,
      );
      itens.clear();
      cliente.clear();
    });
  }

  Future<void> fecharCaixa() async {
    if (caixaAtual == null) return;
    final db = await DB().database;

    await db.update(
      'caixas',
      {
        'data_fechamento': DateTime.now().toIso8601String(),
        'total': totalCaixaAtual,
        'aberto': 0,
      },
      where: 'id = ?',
      whereArgs: [caixaAtual!.id],
    );

    setState(() {
      caixaAtual = null;
      itens.clear();
      cliente.clear();
    });
  }

  double get totalCaixaAtual =>
      vendasDoDia.fold(0.0, (sum, v) => sum + v.total) + totalAtual;

  // ================= AÇÕES =================

  void adicionarItem() {
    if (produtoSelecionado == null) return;

    setState(() {
      itens.add(
        Item(produtoSelecionado!.nome, quantidade, produtoSelecionado!.preco),
      );
      quantidade = 1;
    });
  }

  void removerItem(int index) {
    setState(() => itens.removeAt(index));
  }

  void finalizarVenda() async {
    if (itens.isEmpty || caixaAtual == null) return;

    double totalVenda = itens.fold(0, (sum, i) => sum + i.total);

    await salvarVenda(totalVenda);

    setState(() {
      itens.clear();
      cliente.clear();
    });

    carregarVendas();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Venda finalizada!")));
  }

  // ================= UI =================

  InputDecoration inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Caixa"),
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HistoricoPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.fastfood),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProdutosPage()),
              );
              carregarProdutos();
            },
          ),
          IconButton(
            icon: Icon(Icons.account_balance_wallet),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HistoricoCaixasPage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔒 ABRIR / FECHAR CAIXA
              ElevatedButton(
                onPressed: () {
                  if (caixaAtual == null) {
                    abrirCaixa();
                  } else {
                    fecharCaixa();
                  }
                },
                child: Text(
                  caixaAtual == null ? "Abrir Caixa" : "Fechar Caixa",
                ),
              ),
              SizedBox(height: 10),

              // 💰 CAIXA ATUAL
              Text(
                "Caixa Atual: R\$ ${totalCaixaAtual.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),

              // 👤 CLIENTE
              TextField(controller: cliente, decoration: inputStyle("Cliente")),
              SizedBox(height: 10),

              // 🍔 PRODUTO
              DropdownButtonFormField<Produto>(
                value:
                    produtoSelecionado != null &&
                        produtos.any((p) => p.nome == produtoSelecionado!.nome)
                    ? produtos.firstWhere(
                        (p) => p.nome == produtoSelecionado!.nome,
                      )
                    : null,
                items: produtos.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text("${p.nome} - R\$ ${p.preco}"),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    produtoSelecionado = value;
                  });
                },
                decoration: inputStyle("Produto"),
              ),
              SizedBox(height: 10),

              // 🔢 QUANTIDADE
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove),
                    onPressed: () {
                      if (quantidade > 1) setState(() => quantidade--);
                    },
                  ),
                  Text(quantidade.toString(), style: TextStyle(fontSize: 18)),
                  IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () {
                      setState(() => quantidade++);
                    },
                  ),
                ],
              ),
              SizedBox(height: 10),

              // ➕ ADICIONAR
              ElevatedButton(
                onPressed: adicionarItem,
                child: Text("Adicionar Item"),
              ),
              SizedBox(height: 10),

              // 📋 LISTA
              Expanded(
                child: ListView.builder(
                  itemCount: itens.length,
                  itemBuilder: (context, index) {
                    var item = itens[index];
                    return ListTile(
                      title: Text(item.descricao),
                      subtitle: Text("${item.quantidade}x"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "R\$ ${item.total.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: Colors.red),
                            onPressed: () => removerItem(index),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // 🔽 FINALIZAR
              SafeArea(
                minimum: EdgeInsets.only(bottom: 8),
                child: ElevatedButton(
                  onPressed: caixaAtual != null ? finalizarVenda : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                  ),
                  child: Text("Finalizar Venda"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
