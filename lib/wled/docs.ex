defmodule WLED.Docs do
  @moduledoc false
  def load_examples_from_markdown(file \\ "README.md", search_text) do
    File.read!(file) |> String.split(~r/#{search_text}/) |> Enum.drop(1) |> hd()
  end
end
