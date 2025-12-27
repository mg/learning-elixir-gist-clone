defmodule ElixirGistWeb.AllGistsLive do
  use ElixirGistWeb, :live_view
  alias ElixirGist.Gists

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    gists = Gists.list_gists()

    socket =
      assign(socket, :gists, gists)

    {:noreply, socket}
  end

  def gist(assigns) do
    ~H"""
    <div>
      {@current_user.email} / {@gist.name}
    </div>
    <div>{@gist.updated_at}</div>
    <div>{@gist.description}</div>
    <div>{@gist.markup_text}</div>
    """
  end
end
