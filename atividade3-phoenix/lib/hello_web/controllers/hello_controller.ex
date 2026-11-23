defmodule HelloWeb.HelloController do
  use HelloWeb, :controller

  # ---------------------------------------------------------------------------
  # Desafio prático + rota dinâmica (slides 17-33 e 53)
  # ---------------------------------------------------------------------------

  # /hello/:name -> pattern matching extrai "name" direto do mapa de params
  def world(conn, %{"name" => nome}) do
    render(conn, :world, name: nome, page_title: "Olá Mundo", page_title_suffix: " - INF321")
  end

  # /hello (sem nome) -> reaproveita a cláusula de cima com "world"
  def world(conn, _params), do: world(conn, %{"name" => "world"})

  # ---------------------------------------------------------------------------
  # Atividade prática integradora (slides 75-76)
  # Requisito 2: action saudacao/2
  # Requisito 3: pattern matching no cabeçalho filtra os idiomas "pt" e "en"
  # Requisito 4: "Olá, [Nome]!" / "Hello, [Nome]!"
  # ---------------------------------------------------------------------------

  def saudacao(conn, %{"lang" => "pt", "name" => nome}) do
    render_saudacao(conn, "pt", "Olá", nome, "Saudação")
  end

  def saudacao(conn, %{"lang" => "en", "name" => nome}) do
    render_saudacao(conn, "en", "Hello", nome, "Greeting")
  end

  # Qualquer outro idioma cai aqui. Sem esta cláusula o Phoenix lançaria
  # Phoenix.ActionClauseError (nenhuma cláusula casou com os params).
  def saudacao(conn, %{"lang" => lang, "name" => nome}) do
    conn
    |> put_status(:not_found)
    |> render(:idioma_nao_suportado,
      lang: lang,
      name: nome,
      page_title: "Idioma não suportado",
      page_title_suffix: " - INF321"
    )
  end

  defp render_saudacao(conn, lang, texto, nome, titulo) do
    render(conn, :saudacao,
      lang: lang,
      saudacao: texto,
      name: nome,
      page_title: titulo,
      page_title_suffix: " - INF321"
    )
  end
end
