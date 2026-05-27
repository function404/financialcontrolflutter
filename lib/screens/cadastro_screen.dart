import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../entities/categoria.dart';
import '../entities/lancamento.dart';
import '../repositories/lancamento_repository.dart';

class CadastroScreen extends StatefulWidget {
  final AppDatabase database;
  final LancamentoRepository repository;

  const CadastroScreen({super.key, required this.database, required this.repository});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoCtrl = TextEditingController();
  final _valorCtrl = TextEditingController();
  final _dataCtrl = TextEditingController();

  String _tipoSelecionado = 'receita';
  int? _categoriaIdSelecionada;
  List<Categoria> _categorias = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    // Define a data de hoje como valor inicial padrão
    _dataCtrl.text = "${DateTime.now().day.toString().padLeft(2, '0')}/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}";
    _carregarCategorias();
  }

  // Busca as categorias cadastradas no banco para popular o Dropdown
  Future<void> _carregarCategorias() async {
    final lista = await widget.database.categoriaDao.findAll();
    setState(() {
      _categorias = lista;
      if (lista.isNotEmpty) {
        _categoriaIdSelecionada = lista.first.id;
      }
      _carregando = false;
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_categoriaIdSelecionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, crie uma categoria primeiro!'), backgroundColor: Colors.red),
      );
      return;
    }

    final lancamento = Lancamento(
      descricao: _descricaoCtrl.text,
      valor: double.parse(_valorCtrl.text),
      tipo: _tipoSelecionado,
      data: _dataCtrl.text,
      categoriaId: _categoriaIdSelecionada!,
    );

    await widget.repository.save(lancamento);

    if (!mounted) return;
    Navigator.pop(context, true); // Retorna true informando que um novo registro foi salvo
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Lançamento')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _descricaoCtrl,
                      decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder()),
                      validator: (v) => v == null || v.isEmpty ? 'Informe a descrição' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _valorCtrl,
                      decoration: const InputDecoration(labelText: 'Valor (R\$)', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || double.tryParse(v) == null ? 'Informe um valor válido' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dataCtrl,
                      decoration: const InputDecoration(labelText: 'Data', border: OutlineInputBorder()),
                      validator: (v) => v == null || v.isEmpty ? 'Informe a data' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _tipoSelecionado,
                      decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'receita', child: Text('RECEITA')),
                        DropdownMenuItem(value: 'despesa', child: Text('DESPESA')),
                      ],
                      onChanged: (v) => setState(() => _tipoSelecionado = v!),
                    ),
                    const SizedBox(height: 16),
                    
                    // Tratamento caso não existam categorias inseridas no banco
                    _categorias.isEmpty
                        ? ElevatedButton.icon(
                            icon: const Icon(Icons.add),
                            onPressed: () async {
                              await widget.database.categoriaDao.insertCategoria(
                                Categoria(nome: 'Geral', cor: 'Azul'),
                              );
                              _carregarCategorias();
                            },
                            label: const Text('Criar Categoria Automática (Geral)'),
                          )
                        : DropdownButtonFormField<int>(
                            value: _categoriaIdSelecionada,
                            decoration: const InputDecoration(labelText: 'Categoria', border: OutlineInputBorder()),
                            items: _categorias.map((c) {
                              return DropdownMenuItem(value: c.id, child: Text(c.nome));
                            }).toList(),
                            onChanged: (v) => setState(() => _categoriaIdSelecionada = v),
                          ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _salvar,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Confirmar Lançamento', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}