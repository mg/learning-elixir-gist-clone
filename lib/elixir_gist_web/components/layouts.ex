defmodule ElixirGistWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use ElixirGistWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <header class="navbar px-2 sm:px-2 lg:px-4 flex items-center justify-between bg-base-200">
      <ul class="menu menu-horizontal px-1 gap-x-1">
        <li class="flex relative">
          <a href={~p"/"} class="link-big">
            Gist
          </a>
        </li>
        <li><input type="text" placeholder="Search..." class="input" /></li>
        <li><button class="btn">All gists</button></li>
      </ul>
      <div>
        <div class="dropdown dropdown-end">
          <button
            tabindex="0"
            role="button"
            class="btn btn-ghost btn-circle avatar w-15"
          >
            <.icon name="hero-user-circle" class="w-10 h-8" />
            <.icon name="hero-chevron-down" class="w-5 h-5" />
          </button>
          <ul
            tabindex="-1"
            class="menu menu-sm dropdown-content bg-base-300 rounded-box z-1 mt-3 w-auto p-2 shadow"
          >
            <%= if @current_scope do %>
              <li><a href={~p"/users/settings"}>{@current_scope.user.email}</a></li>
              <li><a href="#">Your gists</a></li>
              <li><a href="#">Saved gists</a></li>
              <li><.link href={~p"/users/log-out"} method="DELETE">Sign out</.link></li>
            <% else %>
              <li><a href={~p"/users/log-in"}>Sign in</a></li>
              <li><a href={~p"/users/register"}>Register</a></li>
            <% end %>
          </ul>
        </div>
      </div>
    </header>
    <main class="px-4 py-20 sm:px-6 lg:px-8">
      <div class="mx-auto max-w-2xl space-y-4">
        {render_slot(@inner_block)}
      </div>
    </main>

    <footer class="dock [h-120px] sm:footer-horizontal bg-neutral text-neutral-content py-4 justify-center">
      footer
    </footer>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end
end
