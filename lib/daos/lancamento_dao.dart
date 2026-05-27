import 'package:floor/floor.dart';
import '../entities/lancamento.dart';

@dao
abstract class LancamentoDao {
  @Query('SELECT * FROM Lancamento')
  Future<List<Lancamento>> findAll();

  @Query('SELECT * FROM Lancamento')
  Stream<List<Lancamento>> watchAll();

  @Query('SELECT * FROM Lancamento WHERE tipo = :tipo')
  Future<List<Lancamento>> findByTipo(String tipo);

  @insert
  Future<void> insertLancamento(Lancamento lancamento);

  @update
  Future<void> updateLancamento(Lancamento lancamento);

  @delete
  Future<void> deleteLancamento(Lancamento lancamento);
}