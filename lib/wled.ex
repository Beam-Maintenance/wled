defmodule WLED do
  @external_resource "README.md"
  @moduledoc """
  Documentation for `WLED`.

  API documentation https://kno.wled.ge/interfaces/json-api/

  ## Examples
  #{WLED.Docs.load_examples_from_markdown("<!-- WLED_EXAMPLES !-->")}
  """
  require Logger
  alias WLED.Connection

  @type t() :: %__MODULE__{
          connection: Req.Request.t() | nil,
          config: %{hostname: String.t()},
          state: %{} | nil,
          info: %{} | nil,
          effects: %{} | nil,
          palettes: %{} | nil
        }
  @type ok() :: {:ok, t()}
  @type error() :: {:error, Exception.t()}
  @type response() :: ok() | error()

  defstruct [
    :connection,
    :config,
    :state,
    :info,
    :effects,
    :palettes
  ]

  @doc """
  Creates a new WLED struct, setting up the connection for API requests.

  # Examples

      iex> WLED.new(%{hostname: "http://localhost:8000"})
      %WLED{config: %{hostname: "http://localhost:8000"}, connection:  %Req.Request{}, ...}
  """
  @spec new(map()) :: t()
  def new(%{} = config), do: %__MODULE__{config: config} |> Connection.new()

  @doc """
  Fetches state, info, effects, and palettes from the WLED controller.

  # Examples

      iex> WLED.get(wled)
      %WLED{config: %{...}, connection: %Req.Request{}, info: %{...}, state: %{...}, ...}
  """
  @path "/"
  @spec get(t()) :: response()
  def get(%__MODULE__{} = wled) do
    case Connection.get(wled, @path) do
      {:ok, %_{body: body}} -> {:ok, update(wled, body)}
      err -> err
    end
  end

  @path "/"
  @spec set(t(), map()) :: Connection.response()
  def set(%__MODULE__{} = wled, %{} = new_state) do
    Logger.debug("Setting new state #{inspect(new_state)}")
    Connection.post(wled, @path, new_state)
  end

  @path "/state"
  @spec state(t()) :: response()
  def state(%__MODULE__{} = wled) do
    case Connection.get(wled, @path) do
      {:ok, %_{body: state}} -> {:ok, %{wled | state: state}}
      err -> err
    end
  end

  def state(%__MODULE__{} = wled, %{} = new_state), do: Connection.post(wled, @path, new_state)

  @path "/info"
  @spec info(t()) :: {:ok, t()} | {:error, Exception.t()}
  def info(%__MODULE__{} = wled) do
    case Connection.get(wled, @path) do
      {:ok, %_{body: info}} -> {:ok, %{wled | info: info}}
      err -> err
    end
  end

  @path "/effects"
  @spec effects(t()) :: response()
  def effects(%__MODULE__{} = wled) do
    case Connection.get(wled, @path) do
      {:ok, %_{body: effects}} -> {:ok, %{wled | effects: effects}}
      err -> err
    end
  end

  @path "/palettes"
  @spec palettes(t()) :: response()
  def palettes(%__MODULE__{} = wled) do
    case Connection.get(wled, @path) do
      {:ok, %_{body: palettes}} -> {:ok, %{wled | palettes: palettes}}
      err -> err
    end
  end

  @spec effect_index(t(), String.t()) :: integer() | nil | {:error, :not_loaded}
  @doc """
  effect_index/2 fetches the index for a given effect name.
  """
  def effect_index(%__MODULE__{effects: effects}, effect_name) when is_list(effects),
    do: Enum.find_index(effects, &(&1 == effect_name))

  def effect_index(%__MODULE__{effects: nil}, _), do: {:error, :not_loaded}

  @spec palette_index(t(), String.t()) :: integer() | nil | {:error, :not_loaded}
  @doc """
  palette_index/2 fetches the index for a given palette name.
  """
  def palette_index(%__MODULE__{palettes: palettes}, palette_name) when is_list(palettes),
    do: Enum.find_index(palettes, &(&1 == palette_name))

  def palette_index(%__MODULE__{palettes: nil}, _), do: {:error, :not_loaded}

  def parse_success({:ok, %_{body: body}}, wled), do: update(wled, body)
  def parse_success(error, _), do: error

  defp update(wled, %{} = body) do
    ["effects", "info", "palettes", "state"]
    |> Enum.reduce(wled, fn key, wled ->
      case body[key] do
        values when not is_nil(values) -> Map.put(wled, String.to_atom(key), values)
        _ -> wled
      end
    end)
  end
end
