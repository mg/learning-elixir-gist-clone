defmodule ElixirGistWeb.GistFormComponent do
  use ElixirGistWeb, :live_component
  import Phoenix.HTML.Form

  alias ElixirGist.{Gists, Gists.Gist}

  def mount(socket) do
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
          <!-- <input type="hidden" name="gist[id]" value={@id} /> -->
          <.input type="hidden" field={@form[:id]} value={@id} />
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

            <div class="flex-grow">
              <.input
                id="gist-textarea"
                phx-hook=".LineNumbers"
                type="textarea"
                field={@form[:markup_text]}
                placeholder="Insert code..."
                spellcheck="false"
                autocomplete="off"
                class="h-[300px] w-full resize-none p-4 focus:ring-0 focus:outline-none"
                phx-debounce="blur"
              />
            </div>
          </div>

          <div class="flex justify-end">
            <%= if @id == :new do %>
              <.button variant="primary" phx-disable-with="Creating...">Create Gist</.button>
            <% else %>
              <.button variant="primary" phx-disable-with="Updating...">Update Gist</.button>
            <% end %>
          </div>
        </div>
      </.form>
    </div>
    """
  end

  @impl true
  def handle_event("validate", %{"gist" => params}, socket) do
    changeset =
      %Gist{}
      |> Gists.change_gist(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, :form, to_form(changeset))}
  end

  def handle_event("create", %{"gist" => params}, socket) do
    if params["id"] == :new do
      create_gist(params, socket)
    else
      update_gist(params, socket)
    end
  end

  defp create_gist(params, socket) do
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

  defp update_gist(params, socket) do
    case Gists.update_gist(socket.assigns.current_user, params) do
      {:ok, gist} ->
        {:noreply,
         socket
         |> put_flash(:info, "Gist #{gist.name} updated successfully.")
         |> push_navigate(to: ~p"/gist?#{[id: gist]}")}

      {:error, :unauthorized} ->
        {:noreply, socket |> put_flash(:error, "You are not authorized to edit this gist.")}
    end
  end
end
