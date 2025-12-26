defmodule ElixirGistWeb.CreateGistLive do
  use ElixirGistWeb, :live_view
  alias ElixirGistWeb.GistFormComponent
  alias ElixirGist.{Gists, Gists.Gist}

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <div class="em-gradient flex items-center justify-center">
        <h1 class="text-4xl font-bold text-white">Share Elixir code, notes, and snippets.</h1>
      </div>

      <.live_component
        module={GistFormComponent}
        id={:new}
        form={to_form(Gists.change_gist(%Gist{}))}
        current_user={@current_scope.user}
      />
    </Layouts.app>
    """
  end
end
