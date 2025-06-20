# The Elixir WLED client.

A library for interacting with WLED hardware via the JSON API.

## Usage

While you can use the `WLED.set/2` function to send raw commands to the WLED device,
the [Commands Module](#commands) `WLED.Cmd` provides easier access to a lot of common commands.

## WLED

<!-- WLED_EXAMPLES !-->
```elixir
    iex> wled = WLED.new(%{hostname: "http://wled.local"})
    %WLED{
      connection: %Req.Request{ ... },
      config: %{hostname: "http://wled.local"},
      state: nil,
      info: nil,
      effects: nil,
      palettes: nil
    }

    iex> {:ok, wled} = wled |> WLED.get()
    %WLED{
      connection: %Req.Request{ ... },
      config: %{hostname: "http://wled.local"},
      state: %{ ... },
      info: %{ ... },
      effects: [ ... ],
      palettes: [ ... ]
    }

    # Call set and get the raw Req.Response back
    iex> wled |> WLED.set(%{on: true})
    %Req.Response{ ... }

    # Call set with the verbose option enabled (updates the WLED struct with
    # values fetch from device) and parse the results
    iex> wled |> WLED.set(%{on: true, v: true}) |> WLED.parse_success(wled)
    %WLED{ ... }

    iex> WLED.new(%{hostname: "http://illegalhost"}) |> WLED.get()
    {:error, %Req.TransportError{reason: :econnrefused}}
```
<!-- WLED_EXAMPLES !-->

## Commands

`WLED.Cmd` functions under the hood call `WLED.set/2`, they will enable the
verbose option as well updating the WLED struct.

`WLED.Cmd` support longer names for options which are translated to the WLED API
shorts, a full list can be found in the `WLED.Cmd.commands_map/0` documentation.

example: `:verbose` -> `:v`

<!-- COMMAND_EXAMPLES !-->
```elixir
    # Turning a device on
    iex> WLED.Cmd.on() |> WLED.Cmd.run(wled)
    %WLED{....}
```
<!-- COMMAND_EXAMPLES !-->

### Segment Commands

<!-- SEGMENT_COMMAND_EXAMPLES !-->
```elixir
    # Turning a segment on by its id
    iex> segment_index = 0
    iex> WLED.Cmd.on() |> WLED.Cmd.with_id(segment_index) |> WLED.Cmd.Segment.new() |> WLED.Cmd.run()
    %WLED{ ... }
```
<!-- COMMAND_EXAMPLES !-->
