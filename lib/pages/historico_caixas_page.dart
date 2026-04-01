import 'package:flutter/material.dart';
import '../database/db.dart';
import '../models/caixa.dart';

class HistoricoCaixasPage extends StatefulWidget {
  @override
  _HistoricoCaixasPageState createState() => _HistoricoCaixasPageState();
}

class _HistoricoCaixasPageState extends State<HistoricoCaixasPage> {
  List<Caixa> caixas = [];

  @override
  void initState() {
    super.initState();
    carregarHistoricoCaixas();
  }

  Future<void> carregarHistoricoCaixas() async {
    final db = await DB().database;
    final result = await db.query('caixas', orderBy: 'id DESC');

    setState(() {
      caixas = result.map((c) => Caixa(
        id: c['id'] as int,
        dataAbertura: c['data_abertura'] as String,
        dataFechamento: c['data_fechamento'] as String?,
        total: (c['total'] as num).toDouble(),
        aberto: (c['aberto'] as int) == 1,
      )).toList();
    });
  }

  String formatarData(String data) {
    try {
      final dt = DateTime.parse(data);
      return "${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')}/${dt.year} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
    } catch(e) {
      return data;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Histórico de Caixas")),
      body: SafeArea(
        child: caixas.isEmpty
            ? Center(child: Text("Nenhum caixa registrado"))
            : ListView.builder(
                itemCount: caixas.length,
                itemBuilder: (context, index) {
                  final c = caixas[index];
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text("Caixa #${c.id}"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4),
                          Text("Abertura: ${formatarData(c.dataAbertura)}"),
                          Text("Fechamento: ${c.dataFechamento != null ? formatarData(c.dataFechamento!) : 'Ainda aberto'}"),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("R\$ ${c.total.toStringAsFixed(2)}",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green)),
                          SizedBox(height: 4),
                          Text(c.aberto ? "Aberto" : "Fechado",
                              style: TextStyle(
                                  color: c.aberto ? Colors.blue : Colors.grey,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}