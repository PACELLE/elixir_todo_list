defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  # Atalhos (aliases) para não digitar o nome completo toda hora
  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  @impl true
  def mount(_params, _session, socket) do
    tasks = Repo.all(Task)
    changeset = Task.changeset(%Task{}, %{})
    form = to_form(changeset)

    socket =
      assign(socket,
        tasks: tasks,
        form: form
      )

    {:ok, socket}
  end

  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    changeset = Task.changeset(%Task{}, task_params)

    socket_atualizado =
      case Repo.insert(changeset) do
        {:ok, _new_task} ->
          novo_changeset_vazio = Task.changeset(%Task{}, %{})

          socket
          |> assign(:tasks, Repo.all(Task))
          |> assign(:form, to_form(novo_changeset_vazio))
          |> put_flash(:info, "Tarefa salva com sucesso!")

        {:error, failed_changeset} ->
          assign(socket, form: to_form(failed_changeset))
      end

    {:noreply, socket_atualizado}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    # 1. Busca a tarefa correspondente no banco
    # (se o id não existir, Repo.get retorna nil)
    task = Repo.get(Task, id)

    # 2. Remove a tarefa (apenas se ela existir)
    socket =
      if task do
        Repo.delete(task)

        socket
        |> assign(:tasks, Repo.all(Task))
        |> put_flash(:info, "Tarefa removida com sucesso!")
      else
        socket
        |> assign(:tasks, Repo.all(Task))
        |> put_flash(:error, "Tarefa não encontrada.")
      end

    # 3. Retorna o novo estado
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_complete", %{"id" => id, "task" => task_params}, socket) do
    # 1. Busca a tarefa correspondente no banco
    task = Repo.get!(Task, id)

    # 2. Lê o novo estado do checkbox
    # (graças ao campo oculto, "completed" é sempre "true" ou "false")
    completed_status = task_params["completed"] == "true"

    # 3. Cria um changeset de ATUALIZAÇÃO partindo da struct vinda do banco
    changeset = Task.changeset(task, %{completed: completed_status})

    # 4. Atualiza o registro no banco de dados e recarrega a lista para atualizar a UI
    socket =
      case Repo.update(changeset) do
        {:ok, _updated_task} ->
          assign(socket, tasks: Repo.all(Task))

        {:error, _failed_changeset} ->
          socket
          |> assign(tasks: Repo.all(Task))
          |> put_flash(:error, "Não foi possível atualizar a tarefa.")
      end

    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="card w-full max-w-lg mx-auto mt-12 bg-base-100 border border-base-300 shadow-xl">
        <div class="card-body p-6 sm:p-8">
          <div class="flex items-center justify-between gap-3 mb-4">
            <h1 class="text-2xl sm:text-3xl font-bold text-base-content">
              Minha Lista de Tarefas
            </h1>
            <span id="task-counter" class="badge badge-primary badge-soft font-medium shrink-0">
              {Enum.count(@tasks, & &1.completed)}/{length(@tasks)} concluídas
            </span>
          </div>

          <%!-- O formulário agora usa @form --%>
          <.form for={@form} id="task-form" phx-submit="save_task" class="space-y-2">
            <.input
              field={@form[:title]}
              type="text"
              label="Nova Tarefa"
              placeholder="O que precisa ser feito?"
            />
            <.button variant="primary" phx-disable-with="Salvando..." class="btn btn-primary w-full">
              Adicionar Tarefa
            </.button>
          </.form>

          <%!-- A LISTA DE TAREFAS --%>
          <div class="mt-6">
            <ul id="task-list" class="divide-y divide-base-200">
              <li
                :if={@tasks == []}
                id="empty-tasks"
                class="py-8 text-center text-base-content/60 italic"
              >
                Nenhuma tarefa cadastrada ainda. Adicione a primeira acima!
              </li>
              <li
                :for={task <- @tasks}
                id={"task-#{task.id}"}
                class="flex justify-between items-center gap-3 py-3 px-2 rounded-lg hover:bg-base-200/60 transition-colors"
              >
                <% task_form = Task.changeset(task, %{}) |> to_form(id: "task-#{task.id}") %>
                <.form
                  for={task_form}
                  id={"task-form-#{task.id}"}
                  phx-change="toggle_complete"
                  phx-value-id={task.id}
                  class="flex-grow"
                >
                  <div class="flex items-center gap-3 [&_.fieldset]:mb-0">
                    <.input
                      type="checkbox"
                      field={task_form[:completed]}
                      class="checkbox checkbox-primary checkbox-sm shrink-0"
                    />
                    <%!-- Um <label> separado para controle total do estilo --%>
                    <label
                      for={task_form[:completed].id}
                      class={[
                        "cursor-pointer select-none transition-all",
                        if(task.completed,
                          do: "line-through text-base-content/45 italic",
                          else: "text-base-content font-medium"
                        )
                      ]}
                    >
                      {task.title}
                    </label>
                  </div>
                </.form>
                <%!-- BOTÃO EXCLUIR --%>
                <.button
                  type="button"
                  id={"delete-task-#{task.id}"}
                  phx-click="delete"
                  phx-value-id={task.id}
                  aria-label="Excluir tarefa"
                  class="btn btn-error btn-xs btn-circle text-white font-bold shadow-sm hover:scale-105 transition-transform"
                >
                  &times; <%!-- Renderiza um "X" --%>
                </.button>
              </li>
            </ul>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end