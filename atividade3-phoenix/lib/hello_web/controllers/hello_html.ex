defmodule HelloWeb.HelloHTML do
  use HelloWeb, :html

  # Cada arquivo em hello_html/ vira uma função deste módulo
  # (world.html.heex -> world/1, saudacao.html.heex -> saudacao/1, ...)
  embed_templates "hello_html/*"

  @doc """
  Helper de apresentação (slides 48-49): deixa cada palavra do nome com a
  primeira letra maiúscula. "joao silva" -> "Joao Silva".
  """
  def format_name(name) do
    name
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  @doc "Bandeira exibida no card de acordo com o idioma."
  def bandeira("pt"), do: "🇧🇷"
  def bandeira("en"), do: "🇺🇸"
end
