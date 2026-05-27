# Controle Financeiro Pessoal 💰

**Faculdade de Tecnologia SENAC Joinville** **Curso:** Análise e Desenvolvimento de Sistemas (ADS) - 5ª Fase  
**Disciplina:** Desenvolvimento para Dispositivos Móveis  
**Aluno:** Lincoln Novais Mezzalira  

---

## 📱 Sobre o Projeto
Este é um aplicativo de controle financeiro pessoal desenvolvido em Flutter. O objetivo principal do projeto é aplicar os conceitos de persistência de dados locais utilizando o banco de dados **SQLite** em conjunto com o ORM **Floor**. 

O aplicativo permite ao usuário registrar receitas e despesas, organizá-las por categorias e visualizar o saldo total calculado dinamicamente direto no banco de dados.

## 🚀 Funcionalidades Implementadas
O projeto cumpre todos os requisitos estabelecidos na atividade prática:
- **Diagrama ER:** Modelagem do banco com chaves primárias (PK), estrangeiras (FK) e cardinalidade 1:N (imagem inclusa neste repositório).
- **Banco de Dados Local:** Configuração do SQLite utilizando os pacotes `sqflite` e `floor`.
- **Entidades e DAOs:** Tabelas `Categoria` e `Lancamento` mapeadas via anotações do Floor (`@Entity`, `@PrimaryKey`, `@ForeignKey`).
- **Padrão Repository:** Camada extra (`LancamentoRepository`) para isolar o acesso ao banco de dados da interface do usuário.
- **Consultas Complexas:** Utilização de `rawQuery` com SQL nativo (SUM e CASE WHEN) para calcular o saldo total (Receitas - Despesas).
- **Interface Reativa:** Utilização de `StreamBuilder` (`watchAll()`) para atualizar a lista de lançamentos e o saldo na tela em tempo real, sem necessidade de `setState` manual ao inserir ou deletar registros.
- **Filtros e Exclusão:** Filtro por tipo de lançamento (Receita/Despesa/Todos) e exclusão com confirmação via `AlertDialog`.

## 🛠️ Tecnologias Utilizadas
- **Flutter / Dart**
- **sqflite** (Banco de Dados Local)
- **Floor** (ORM para abstração e mapeamento de dados)
- **build_runner & floor_generator** (Geração automática de código)

## 🗂️ Estrutura do Banco de Dados
A modelagem segue a seguinte estrutura:
- **Categoria:** `id` (PK), `nome`, `cor`.
- **Lancamento:** `id` (PK), `descricao`, `valor`, `tipo`, `data`, `categoria_id` (FK).

## 💻 Como executar o projeto
1. Clone este repositório:
```bash
git clone git@github.com:function404/financialcontrolflutter.git
```

2. Acesse a pasta do projeto:
```bash
cd financialcontrolflutter
```

3. Instale as dependências:
```bash
flutter pub get
```

4. Gere os arquivos automáticos do banco de dados (Floor):
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

5. Execute o aplicativo:
```bash
flutter run
```