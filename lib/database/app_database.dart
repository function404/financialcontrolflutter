import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../entities/categoria.dart';
import '../entities/lancamento.dart';
import '../daos/categoria_dao.dart';
import '../daos/lancamento_dao.dart';

// Esta linha é obrigatória para o Floor gerar a implementação automática
part 'app_database.g.dart'; 

@Database(version: 1, entities: [Categoria, Lancamento])
abstract class AppDatabase extends FloorDatabase {
  CategoriaDao get categoriaDao;
  LancamentoDao get lancamentoDao;

  // Executa o cálculo do saldo total (Receitas - Despesas) usando SQL Puro conforme o PDF
  Future<double> calcularSaldoTotal() async {
    final result = await database.rawQuery('''
      SELECT
        SUM(CASE WHEN tipo = 'receita' THEN valor ELSE 0 END) AS total_receitas,
        SUM(CASE WHEN tipo = 'despesa' THEN valor ELSE 0 END) AS total_despesas
      FROM Lancamento
    ''');

    if (result.isEmpty || result.first['total_receitas'] == null && result.first['total_despesas'] == null) {
      return 0.0;
    }

    // Recupera os valores mapeados convertendo com segurança para double
    final totalReceitas = (result.first['total_receitas'] as num?)?.toDouble() ?? 0.0;
    final totalDespesas = (result.first['total_despesas'] as num?)?.toDouble() ?? 0.0;

    // Retorna o saldo final (Receitas - Despesas)
    return totalReceitas - totalDespesas;
  }
}