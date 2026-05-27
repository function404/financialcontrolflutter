import '../daos/lancamento_dao.dart';
import '../entities/lancamento.dart';

class LancamentoRepository {
  final LancamentoDao _lancamentoDao;

  LancamentoRepository(this._lancamentoDao);

  // Busca todos os lançamentos de forma assíncrona
  Future<List<Lancamento>> getAll() => _lancamentoDao.findAll();

  // Observa os lançamentos em tempo real
  Stream<List<Lancamento>> watchAll() => _lancamentoDao.watchAll();

  // Filtra por tipo (receita ou despesa) conforme o PDF
  Future<List<Lancamento>> getByTipo(String tipo) => _lancamentoDao.findByTipo(tipo);

  // Insere se for novo (id nulo) ou atualiza se já existir, conforme a aula do professor
  Future<void> save(Lancamento lancamento) {
    return lancamento.id == null
      ? _lancamentoDao.insertLancamento(lancamento)
      : _lancamentoDao.updateLancamento(lancamento);
  }

  // Remove um lançamento do banco de dados
  Future<void> remove(Lancamento lancamento) => _lancamentoDao.deleteLancamento(lancamento);
}