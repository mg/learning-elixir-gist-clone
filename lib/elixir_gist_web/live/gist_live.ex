defmodule ElixirGistWeb.GistLive do
  use ElixirGistWeb, :live_view
  alias ElixirGistWeb.GistFormComponent
  alias ElixirGist.{Gists, Gists.Gist}

  def mount(%{"id" => id}, _session, socket) do
    gist = Gists.get_gist!(id)

    {:ok, relative_time} = Timex.format(gist.updated_at, "{relative}", :relative)
    gist = Map.put(gist, :relative, relative_time)
    {:ok, assign(socket, gist: gist)}
  end

  def mount(_params, _session, socket) do
    {:ok, assign(socket, gist: nil)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    case Gists.delete_gist(socket.assigns.current_scope.user, id) do
      {:ok, gist} ->
        {:noreply,
         socket
         |> put_flash(:info, "Gist #{gist.name} deleted successfully.")
         |> push_navigate(to: ~p"/")}

      {:error, :unauthorized} ->
        {:noreply, socket |> put_flash(:error, "You are not authorized to delete this gist.")}
    end
  end

  def handle_event("edit", %{"id" => id}, socket) do
  end
end
