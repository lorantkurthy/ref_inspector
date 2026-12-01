defmodule RefInspector.Downloader.Adapter.Hackney do
  @moduledoc false

  alias RefInspector.Config

  @behaviour RefInspector.Downloader.Adapter

  @impl RefInspector.Downloader.Adapter
  def read_remote(location) do
    _ = Application.ensure_all_started(:hackney)

    http_opts = Config.get(:http_opts, [])

    case :hackney.get(location, [], [], http_opts) do
      # hackney 4.x: get/4 returns the full response body directly and
      # body/1 only accepts a connection pid.
      {:ok, _, _, body} when is_binary(body) -> {:ok, body}
      {:ok, _, _, body} when is_list(body) -> {:ok, IO.iodata_to_binary(body)}
      # hackney 1.x: get/4 returns a client reference; read the body from it.
      {:ok, _, _, client} -> :hackney.body(client)
      {:error, _} = error -> error
    end
  end
end
