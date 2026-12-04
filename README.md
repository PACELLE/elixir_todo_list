# Todo List — Elixir + Phoenix LiveView

> 🎥 **Vídeo de Apresentação:** [Inserir link do vídeo (YouTube / Google Drive)](#)

**Integrantes da Dupla:**
- `[Nome Completo do Integrante 1]`
- `[Nome Completo do Integrante 2]`

**Tutorial Original:** [Como Criar um App "Todo List" com Elixir e LiveView do Zero](https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/)

---

## Descrição

Aplicação web de lista de tarefas (**Todo List**) desenvolvida de forma incremental com arquitetura **full-stack funcional e reativa** utilizando **Elixir** e **Phoenix LiveView**:

- **Elixir & Phoenix 1.8 + LiveView 1.2:** o estado vive no servidor (BEAM) e a interface reage em tempo real via WebSocket, sem necessidade de frontend JavaScript separado;
- **Ecto + SQLite (`ecto_sqlite3`):** persistência local com schema (`Task`), migrations, validação declarativa via `Ecto.Changeset` e operações CRUD com `Repo`;
- **Tailwind CSS v4 + daisyUI:** estilização responsiva e componentes de interface (`card`, `badge`, `checkbox`, `btn`, alertas de flash) com tema claro consistente.

### Funcionalidades

- **Criar tarefas** com validação de título obrigatório e atualização imediata com `to_form/2`;
- **Listar tarefas** com contador de progresso (`concluídas/total`) e estado vazio;
- **Concluir/reabrir tarefas (toggle)** em tempo real via `phx-change` e checkbox;
- **Excluir tarefas** com botão dedicado e feedback por flash message;
- **Persistência garantida** em SQLite mesmo após reiniciar o servidor.

---

## Pré-requisitos

| Ferramenta | Versão recomendada |
| --- | --- |
| **Erlang/OTP** | 26+ |
| **Elixir** | 1.17+ |
| **Node.js** | 18+ (opcional/ambiente de desenvolvimento) |

---

## Como Rodar Localmente

1. **Clone o repositório e entre na pasta do projeto:**

   ```bash
   git clone https://github.com/PACELLE/elixir_todo_list.git
   cd elixir_todo_list
   ```

2. **Instale as dependências e compile os assets:**

   ```bash
   mix deps.get
   mix setup
   ```

3. **Crie o banco de dados SQLite e execute as migrations:**

   ```bash
   mix ecto.create
   mix ecto.migrate
   ```

4. **Inicie o servidor Phoenix:**

   ```bash
   mix phx.server
   ```

   *(Ou `iex -S mix phx.server` para abrir junto ao console interativo do Elixir.)*

5. **Acesse no navegador:**

   Abra [http://localhost:4000](http://localhost:4000).

---

## Estrutura Principal

| Arquivo / Pasta | Papel |
| --- | --- |
| `lib/elixir_todo_list_web/live/todo_live.ex` | LiveView principal (`mount`, `handle_event` para criar/concluir/excluir e template HEEx) |
| `lib/elixir_todo_list/task.ex` | Schema `Task` (`title`, `completed`) e `changeset/2` |
| `lib/elixir_todo_list/repo.ex` | Repositório Ecto configurado com `Ecto.Adapters.SQLite3` |
| `lib/elixir_todo_list_web/components/layouts/root.html.heex` | Layout raiz HTML e definição do tema `light` do daisyUI |
| `lib/elixir_todo_list_web/router.ex` | Definição da rota raiz `/` apontando para `TodoLive` |
| `priv/repo/migrations/` | Migrations de criação da tabela `tasks` |
