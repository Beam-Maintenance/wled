defmodule WLEDTest do
  use ExUnit.Case
  # doctest WLED

  test "new/1" do
    wled = WLED.new(%{hostname: "http://localhost"})
    assert wled.config == %{hostname: "http://localhost"}
    assert is_struct(wled.connection, Req.Request)
  end
end
