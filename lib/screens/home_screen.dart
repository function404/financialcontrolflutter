import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../repositories/lancamento_repository.dart';
import '../entities/lancamento.dart';
import '../screens/cadastro_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppDatabase database;
  final LancamentoRepository repository;

  const HomeScreen({super.key, required this.database, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filtroAtual = 'Todos';
  double _saldoTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _atualizarSaldo();
  }

  // Consulta o saldo via rawQuery direto no banco de dados
  Future<void> _atualizarSaldo() async {
    final saldo = await widget.database.calcularSaldoTotal();
    setState(() => _saldoTotal = saldo);
  }

  // Modal de confirmação exigido pela atividade
  void _confirmarExclusao(Lancamento lancamento) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Lançamento?'),
        content: Text('Tem certeza que deseja excluir "${lancamento.descricao}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              await widget.repository.remove(lancamento);
              _atualizarSaldo(); // Atualiza o saldo após remover
              if (!mounted) return;
              Navigator.pop(ctx);
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Controle Financeiro'),
            Text('Saldo: R\$ ${_saldoTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filtro por tipo (DropdownButton)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<String>(
              value: _filtroAtual,
              isExpanded: true,
              items: ['Todos', 'receita', 'despesa'].map((String valor) {
                return DropdownMenuItem<String>(value: valor, child: Text(valor.toUpperCase()));
              }).toList(),
              onChanged: (novoValor) {
                if (novoValor != null) setState(() => _filtroAtual = novoValor);
              },
            ),
          ),
          
          // Lista Reativa com StreamBuilder
          Expanded(
            child: StreamBuilder<List<Lancamento>>(
              stream: widget.repository.watchAll(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                // Filtrando em memória para manter a reatividade do Stream intacta
                var lancamentos = snapshot.data!;
                if (_filtroAtual != 'Todos') {
                  lancamentos = lancamentos.where((l) => l.tipo == _filtroAtual).toList();
                }

                if (lancamentos.isEmpty) return const Center(child: Text('Nenhum lançamento encontrado.'));

                return ListView.builder(
                  itemCount: lancamentos.length,
                  itemBuilder: (context, index) {
                    final lancamento = lancamentos[index];
                    final isReceita = lancamento.tipo == 'receita';
                    
                    return ListTile(
                      leading: Icon(
                        isReceita ? Icons.arrow_upward : Icons.arrow_downward,
                        color: isReceita ? Colors.green : Colors.red,
                      ),
                      title: Text(lancamento.descricao),
                      subtitle: Text(lancamento.data),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('R\$ ${lancamento.valor.toStringAsFixed(2)}', 
                               style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmarExclusao(lancamento),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CadastroScreen(
                database: widget.database,
                repository: widget.repository,
              ),
            ),
          ).then((atualizar) {
            if (atualizar == true) {
              _atualizarSaldo();
            }
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}