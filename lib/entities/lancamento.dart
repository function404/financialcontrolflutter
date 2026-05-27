import 'package:floor/floor.dart';
import 'categoria.dart';

@Entity(
  foreignKeys: [
    ForeignKey(
      childColumns: ['categoria_id'],
      parentColumns: ['id'],
      entity: Categoria,
    )
  ],
)
class Lancamento {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final String descricao;
  final double valor;
  final String tipo; 
  final String data;

  @ColumnInfo(name: 'categoria_id')
  final int categoriaId;

  Lancamento({
    this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.data,
    required this.categoriaId,
  });
} 