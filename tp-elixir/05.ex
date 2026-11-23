defmodule LanguageList do
  def new, do: []

  def add(list, language), do: [language | list]

  def remove([_primeira | resto]), do: resto

  def first([primeira | _resto]), do: primeira

  def count(list), do: length(list)

  def functional_list?(list), do: Enum.member?(list, "Elixir")
end
