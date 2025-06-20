defmodule WLED.Cmd do
  @external_resource "README.md"
  @moduledoc """
  The `WLED.Cmd` module contains all the functions to send more complex commands
  to the WLED API.

  The Cmd functions support long names for options and commands, they get
  translated to the WLED API shorts before the API call happens. A full list of
  commands is accessible via the `WLED.Cmd.commands_map/0` function.

  ## Examples
  #{WLED.Docs.load_examples_from_markdown("<!-- COMMAND_EXAMPLES !-->")}
  """
  require Logger
  import WLED.Guards
  import Map, only: [merge: 2]

  @commands_map [
    brightness: :bri,
    effect: :fx,
    palette: :pal,
    playlist: :pl,
    preset: :ps,
    segment: :seg,
    verbose: :v
  ]

  @type wled() :: WLED.t()
  @type response() :: wled() | WLED.Connection.error()

  @type command_value() :: integer() | boolean() | String.t() | atom() | list()
  @type command() :: atom()
  @type commands() :: %{command() => command_value()}

  @spec new(commands(), boolean()) :: commands()
  @doc """
  Cmd.new/2 takes a map of commands and translates them in to their short forms, optionally
  appending on the verbose flag.

  ## Examples

      iex> %{on: true} |> WLED.Cmd.new()
      %{on: true, v: true}

      iex> %{brightness: 20} |> WLED.Cmd.new()
      %{bri: 20, v: true}

      # New command without verbose
      iex> %{brightness: 20} |> WLED.Cmd.new(false)
      %{bri: 20}
  """
  def new(cmds, verbose \\ true)
  def new(%{} = cmds, true), do: cmds |> Map.put(:verbose, true) |> Map.new(&into_command/1)
  def new(%{} = cmds, false), do: Map.new(cmds, &into_command/1)

  @spec run(commands(), wled()) :: response()
  @doc """
  Runs the commands.

  ## Examples

      iex> WLED.Cmd.on() |> WLED.Cmd.run(wled)
      %WLED{ ... }
  """
  def run(%{} = cmds, %WLED{} = wled) do
    cmds = new(cmds)
    wled |> WLED.set(cmds) |> WLED.parse_success(wled)
  end

  @payload %{on: true}
  @spec on(commands()) :: commands()
  @spec on(integer()) :: commands()
  @doc """
  Creates a on payload.

  Running the following payload:
      #{inspect(@payload)}

  ## Examples

      iex> WLED.Cmd.on()
      %{on: true}

      # Turn on and set a new brightness value
      iex> WLED.Cmd.on(100)
      %{on: true, brightness: 100}
  """
  def on(cmds \\ %{})
  def on(%{} = cmds), do: merge(cmds, @payload)
  def on(brightness) when is_brightness(brightness), do: on(%{brightness: brightness})

  @payload %{on: false}
  @spec off(commands()) :: commands()
  @doc """
  Creates an off command.

  Running the following payload:
      #{inspect(@payload)}

  ## Examples

      iex> WLED.Cmd.off()
      %{on: false}
  """
  def off(cmds \\ %{}), do: merge(cmds, @payload)

  @spec with_id(commands(), integer()) :: commands()
  @doc """
  Appends the id to the command set.

  ## Examples

      iex> WLED.Cmd.on() |> WLED.Cmd.with_id(100)
      %{on: true, id: 100}
  """
  def with_id(%{} = cmds, id) when is_integer(id), do: merge(cmds, %{id: id})

  defmodule Segment do
    @moduledoc """
    The WLED.Cmd.Segment module contains all the functions to send more complex commands
    to a segment.

    ## Examples
    #{WLED.Docs.load_examples_from_markdown("<!-- SEGMENT_COMMAND_EXAMPLES !-->")}
    """
    alias WLED.Cmd

    @type wled() :: WLED.t()
    @type response() :: WLED.Cmd.response()
    @type segment_commands() :: list(Cmd.commands())

    @spec new(segment_commands()) :: %{segment: segment_commands()}
    @spec new(Cmd.commands()) :: %{segment: segment_commands()}
    @doc """
    Segment.new/1 takes a list of segments and their commands and translates them in
    to commands for the API.

    See: https://kno.wled.ge/interfaces/json-api/#contents-of-the-segment-object

    ## Examples

        iex> [%{id: 1, brightness: 20, on: true}, %{id: 2, on: false}] |> WLED.Cmd.Segment.new()
        %{segment: [%{id: 1, bri: 20, on: true}, %{id: 2, on: false}]}

        iex> %{on: true, brightness: 100} |> WLED.Cmd.Segment.new()
        %{segment: [%{on: true, bri: 100}]}
    """
    def new(cmds) when is_list(cmds), do: %{segment: Enum.map(cmds, &Cmd.new(&1, false))}
    def new(%{} = cmds), do: cmds |> List.wrap() |> new()

    @spec append(%{:segment => segment_commands()}, map()) :: %{:segment => segment_commands()}
    @spec append(%{:seg => segment_commands()}, map()) :: %{:seg => segment_commands()}
    @doc """
    Segment.append/2 appends a map of commands on to an existing command with a segment key.

    ## Examples

        iex> %{segment: [%{id: 1, bri: 20, on: true}]} |> WLED.Cmd.Segment.append(%{id: 2, on: false})
        %{segment: [%{id: 1, bri: 20, on: true}, %{id: 2, on: false}]}
    """
    def append(%{segment: cmds}, cmd) when is_list(cmds),
      do: %{segment: cmds ++ List.wrap(Cmd.new(cmd, false))}

    def append(%{seg: cmds}, cmd) when is_list(cmds),
      do: %{seg: cmds ++ List.wrap(Cmd.new(cmd, false))}

    @spec run(segment_commands(), wled()) :: response()
    @spec run(%{:segment => segment_commands()}, wled()) :: response()
    @spec run(%{:seg => segment_commands()}, wled()) :: response()
    def run(cmds, %WLED{} = wled) when is_list(cmds), do: cmds |> new() |> run(wled)
    def run(%{segment: _} = cmd, %WLED{} = wled), do: Cmd.run(cmd, wled)
    def run(%{seg: _} = cmd, %WLED{} = wled), do: Cmd.run(cmd, wled)

    @spec effect(integer()) :: Cmd.commands()
    @spec effect(wled(), String.t()) :: Cmd.commands()
    @doc """
    Creates an effect command, using the index or looking it up in the wled.effects list.

    ## Examples

        iex> WLED.Cmd.Segment.effect(20)
        %{effect: 20}

        # Looking up by the effects name
        iex> wled = %WLED{effects: ["foo", "bar", "baz"]}
        iex> WLED.Cmd.Segment.effect(wled, "bar")
        %{effect: 1}
    """
    def effect(effect_index) when is_integer(effect_index), do: %{effect: effect_index}

    def effect(%WLED{} = wled, effect) when is_binary(effect) do
      case WLED.effect_index(wled, effect) do
        index when is_integer(index) -> effect(index)
        _ -> {:error, :not_found}
      end
    end

    @spec palette(integer()) :: Cmd.commands()
    @spec palette(wled(), String.t()) :: Cmd.commands()
    @doc """
    Creates a palette command, using the index or looking it up in the wled.palettes list.

    ## Examples

        iex> WLED.Cmd.Segment.palette(20)
        %{palette: 20}

        # Looking up by the palettes name
        iex> wled = %WLED{palettes: ["foo", "bar", "baz"]}
        iex> WLED.Cmd.Segment.palette(wled, "bar")
        %{palette: 1}
    """
    def palette(pallette_index) when is_integer(pallette_index),
      do: %{palette: pallette_index}

    def palette(%WLED{} = wled, palette) when is_binary(palette) do
      case WLED.palette_index(wled, palette) do
        index when is_integer(index) -> palette(index)
        _ -> {:error, :not_found}
      end
    end
  end

  @spec commands_map() :: Keyword.t()
  @doc """
  A full list of the translatable commands.

  ```
  #{Enum.map_join(@commands_map, "\n", fn {l, s} -> "#{l} -> #{s}" end)}
  ```
  """
  def commands_map, do: @commands_map

  @spec into_command({command(), command_value()}) :: {command(), command_value()}
  @spec into_command(command(), command_value()) :: {command(), command_value()}
  @doc """
  into_command/1 and into_command/2 takes the long version of a `WLED.Cmd.command()` and
  translates it the short supported by the JSON API.

  Defaulting to passing the value through if it is an unknown or unmapped command.

  # Example

      iex> WLED.Cmd.into_command({:verbose, true})
      {:v, true}

      iex> WLED.Cmd.into_command(:verbose, true)
      {:v, true}

      # Translating an unknown command
      iex> WLED.Cmd.into_command(:unknown_command, true)
      {:unknown_command, true}
  """
  Enum.each(@commands_map, fn {elixir_cmd, api_cmd} ->
    def into_command({unquote(elixir_cmd), value}), do: {unquote(api_cmd), value}
  end)

  def into_command(cmd, value), do: into_command({cmd, value})
  def into_command(v), do: v
end
