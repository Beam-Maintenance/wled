defmodule WLED.Connection do
  @moduledoc """
  WLED.Connection creates a configured Req.Request for calling out to the WLED JSON API.
  """
  @type error() :: {:error, Exception.t()}
  @type ok() :: {:ok, Req.Response.t()}
  @type response :: ok() | error()

  @spec new(WLED.t()) :: WLED.t()
  def new(%WLED{config: config} = wled),
    do: %{wled | connection: Req.new(base_url: config.hostname <> "/json")}

  @spec get(WLED.t(), String.t()) :: response()
  def get(%WLED{connection: connection}, path), do: connection |> Req.get(url: path)

  @spec post(WLED.t(), String.t(), map()) :: response()
  def post(%WLED{connection: connection}, path, %{} = body),
    do: connection |> Req.post(url: path, json: body)
end
