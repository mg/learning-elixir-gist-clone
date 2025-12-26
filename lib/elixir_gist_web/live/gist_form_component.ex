defmodule ElixirGistWeb.GistFormComponent do
  use ElixirGistWeb, :live_component
  import Phoenix.HTML.Form

  alias ElixirGist.{Gists, Gists.Gist}

  def mount(socket) do
    socket =
      assign(
        socket,
        form: to_form(Gists.change_gist(%Gist{}))
      )

    {:ok, socket}
  end
  
  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <script :type={Phoenix.LiveView.ColocatedHook} name=".LineNumbers">
        export default {
          mounted() {
            const lineNumbersText = document.querySelector("#line-numbers")

            this.el.addEventListener("input", () => {
              this.updateLineNumbers()
            })

            this.el.addEventListener("scroll", () => {
              lineNumbersText.scrollTop = this.el.scrollTop
            })

            this.el.addEventListener("keydown", (e) => {
              if (e.key === "Tab") {
                e.preventDefault()
                const start = this.el.selectionStart
                const end = this.el.selectionEnd
                this.el.value = this.el.value.substring(0, start) + "\t" + this.el.value.substring(end)
                this.el.selectionStart = this.el.selectionEnd = start + 1
              }
            })
            
            this.handleEvent("clear-textareas", () => {
              this.el.value = ""
              lineNumbersText.value = "1\n"
            })

            this.updateLineNumbers()
          },

          updateLineNumbers() {
            const lineNumbersText = document.querySelector("#line-numbers")
            const lines = this.el.value.split("\n")
            lineNumbersText.value = lines.map((_, index) => index + 1).join("\n") + "\n"
          },
        };
      </script>

      <.form for={@form} phx-submit="create" phx-change="validate" phx-target={@myself}>
        <div class="justify-center px-28 w-full space-y-4 mb-10">
          <.input
            field={@form[:description]}
            placeholder="Gist description..."
            autocomplete="off"
            phx-debounce="blur"
          />
          <.input
            field={@form[:name]}
            placeholder="Filename including extenesion..."
            autocomplete="off"
            phx-debounce="blur"
          />
          <div id="gist-wrapper" class="flex w-full border" phx-update="ignore">
            <div class="fieldset mb-2">
              <textarea id="line-numbers" class="py-4" readonly tabindex="-1">
            <%= "1\n" %>
          </textarea>
            </div>
            <.input
              id="gist-textarea"
              phx-hook=".LineNumbers"
              type="textarea"
              field={@form[:markup_text]}
              placeholder="Insert code..."
              spellcheck="false"
              autocomplete="off"
              class="h-[300px] w-full resize-none p-4 focus:ring-0 focus:outline-none"
              fieldset_class="w-full"
              phx-debounce="blur"
            />
          </div>

          <div class="flex justify-end">
            <.button variant="primary" phx-disable-with="Creating...">Create Gist</.button>
          </div>
        </div>
      </.form>
    </div>
    """
  end

  @impl true
  def handle_event(
        "create",
        %{
          "gist" =>
            %{"description" => _description, "name" => _name, "markup_text" => _markup_text} =
              params
        },
        socket
      ) do
    case Gists.create_gist(socket.assigns.current_user, params) do
      {:ok, gist} ->
        push_event(socket, "clear-textareas", %{})
        changeset = Gists.change_gist(%Gist{})
        socket = assign(socket, :form, to_form(changeset))
        {:noreply, push_navigate(socket, to: ~p"/gist?#{[id: gist]}")}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  def handle_event("validate", %{"gist" => params}, socket) do
    changeset =
      %Gist{}
      |> Gists.change_gist(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end
end
