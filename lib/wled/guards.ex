defmodule WLED.Guards do
  @moduledoc """
  WLED.Guards holds some useful guards for validating WLED input types.
  """
  defguard is_brightness(value) when is_integer(value) and value >= 0 and value <= 255
end
