defmodule ElixirGistWeb.CreateGistLive do
  use ElixirGistWeb, :live_view
  alias ElixirGistWeb.GistFormComponent

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end
end
