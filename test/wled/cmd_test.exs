defmodule WLED.CmdTest do
  use ExUnit.Case
  doctest WLED.Cmd, only: [new: 2, on: 1, off: 1, with_id: 2, into_command: 1]
  doctest WLED.Cmd.Segment, only: [new: 1, append: 2, effect: 1, palette: 1]

  alias WLED.Cmd
  alias WLED.Cmd.Segment

  setup do
    [wled: %WLED{config: %{hostname: "http://example.com"}}]
  end

  describe "new/1" do
    test "verbose flag is set to true" do
      cmd = Cmd.new(%{on: true})
      assert cmd[:v] == true
    end

    test "commands are translated from human readable to API shortened" do
      cmd = Cmd.new(%{effect: 22})
      assert cmd[:fx] == 22
    end
  end

  describe "Segment.new/1" do
    setup do
      [cmd: Segment.new([%{on: true}])]
    end

    test "a new map is created with the segment key", %{cmd: cmd} do
      assert Map.has_key?(cmd, :segment)
    end
  end

  describe "Segment.append/2" do
    test "appends a new segment command on the end" do
      cmd = [%{id: 2}] |> Segment.new() |> Segment.append(%{id: 3})
      assert List.last(cmd.segment) == %{id: 3}
    end
  end
end
