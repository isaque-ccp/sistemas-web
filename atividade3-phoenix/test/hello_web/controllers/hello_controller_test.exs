defmodule HelloWeb.HelloControllerTest do
  use HelloWeb.ConnCase, async: true

  describe "GET /hello" do
    test "sem nome usa World", %{conn: conn} do
      conn = get(conn, ~p"/hello")
      assert html_response(conn, 200) =~ "Hello, World!"
    end

    test "com nome capitaliza o parâmetro", %{conn: conn} do
      conn = get(conn, ~p"/hello/phoenix")
      assert html_response(conn, 200) =~ "Hello, Phoenix!"
    end

    test "define o título da página", %{conn: conn} do
      conn = get(conn, ~p"/hello/phoenix")
      html = html_response(conn, 200)
      assert html =~ "Olá Mundo"
      assert html =~ " - INF321"
    end
  end

  describe "GET /saudacao/:lang/:name" do
    test "pt responde Olá", %{conn: conn} do
      conn = get(conn, ~p"/saudacao/pt/lucas")
      assert html_response(conn, 200) =~ "Olá, Lucas!"
    end

    test "en responde Hello", %{conn: conn} do
      conn = get(conn, ~p"/saudacao/en/lucas")
      assert html_response(conn, 200) =~ "Hello, Lucas!"
    end

    test "nome com espaço vira Nome Sobrenome", %{conn: conn} do
      conn = get(conn, ~p"/saudacao/pt/#{"joao silva"}")
      assert html_response(conn, 200) =~ "Olá, Joao Silva!"
    end

    test "idioma desconhecido responde 404", %{conn: conn} do
      conn = get(conn, ~p"/saudacao/es/lucas")
      assert html_response(conn, 404) =~ "não suportado"
    end
  end

  describe "HelloWeb.HelloHTML.format_name/1" do
    test "capitaliza cada palavra" do
      assert HelloWeb.HelloHTML.format_name("mARIA de souza") == "Maria De Souza"
    end
  end
end
