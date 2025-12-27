defmodule ElixirGistWeb.Utils.DateFormat do
  def as_relative(datetime) do
    {:ok, relative_time} = Timex.format(datetime, "{relative}", :relative)
    relative_time
  end
end
