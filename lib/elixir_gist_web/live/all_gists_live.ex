defmodule ElixirGistWeb.AllGistsLive do
  use ElixirGistWeb, :live_view
  alias ElixirGist.Gists
  alias ElixirGistWeb.Utils.DateFormat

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
    <div class="flex justify-center items-start px-28 w-full">
      <div class="flex justify-between w-full">
        <div class="flex flex-col">
          <div>
            {@gist.user_id} / {@gist.name}
          </div>
          <div>{DateFormat.as_relative(@gist.updated_at)}</div>
          <div>{@gist.description}</div>
        </div>
      </div>
      <div class="flex items-center">
        <.icon name="hero-chat-bubble-bottom-center-text" />
        <span class="h-6 px-1 mr-2">0</span>
        <.icon name="hero-bookmark" />
        <span class="h-6 px-1">0</span>
      </div>
    </div>

    <div id="gist-wrapper" class="flex w-full px-28 pt-4">
      <code>
        <pre>
          {get_preview_text(@gist.markup_text)}
        </pre>
      </code>
    </div>
    """
  end

  defp get_preview_text(markup_text) when not is_nil(markup_text) do
    lines =
      markup_text
      |> String.split("\n")

    if length(lines) > 10 do
      (Enum.take(lines, 9) ++ ["..."]) |> Enum.join("\n")
    else
      markup_text
    end
  end

  defp get_preview_text(_markup_text), do: ""
end
