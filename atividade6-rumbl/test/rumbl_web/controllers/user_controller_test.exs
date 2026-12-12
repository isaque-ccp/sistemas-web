defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase, async: true

  alias Rumbl.Accounts
  alias Rumbl.Repo

  setup do
    {:ok, jose} = Accounts.register_user(%{name: "José", username: "jose", password: "senha123"})

    {:ok, bruce} =
      Accounts.register_user(%{name: "Bruce", username: "bruce", password: "senha123"})

    %{jose: jose, bruce: bruce}
  end

  test "anônimo é redirecionado ao tentar editar", %{conn: conn, jose: jose} do
    conn = get(conn, "/users/#{jose.id}/edit")
    assert redirected_to(conn) == "/"

    assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
             "You must be logged in to access that page"
  end

  test "usuário autenticado visualiza e atualiza o próprio perfil", %{conn: conn, jose: jose} do
    conn = init_test_session(conn, %{user_id: jose.id})
    assert conn |> get("/users/#{jose.id}/edit") |> html_response(200) =~ "Edit profile"

    result =
      put(conn, "/users/#{jose.id}", %{
        "user" => %{"name" => "José Atualizado", "password_hash" => "not-allowed"}
      })

    assert redirected_to(result) == "/users/#{jose.id}"
    updated = Repo.reload!(jose)
    assert updated.name == "José Atualizado"
    assert updated.password_hash == jose.password_hash
  end

  test "usuário autenticado não abre o formulário de outro perfil", %{
    conn: conn,
    jose: jose,
    bruce: bruce
  } do
    conn = conn |> init_test_session(%{user_id: jose.id}) |> get("/users/#{bruce.id}/edit")
    assert redirected_to(conn) == "/"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "You cannot edit other users"
  end

  test "alteração de outro perfil é recusada e não muda o banco", %{
    conn: conn,
    jose: jose,
    bruce: bruce
  } do
    conn =
      conn
      |> init_test_session(%{user_id: jose.id})
      |> put("/users/#{bruce.id}", %{"user" => %{"name" => "Outro Nome"}})

    assert redirected_to(conn) == "/"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "You cannot edit other users"
    assert Repo.reload!(bruce).name == "Bruce"
  end

  test "cadastro cria conta com hash e inicia sessão", %{conn: conn} do
    conn =
      post(conn, "/users", %{
        "user" => %{"name" => "Max", "username" => "max", "password" => "segredo123"}
      })

    assert redirected_to(conn) == "/users"
    user = Accounts.get_user_by_username("max")
    assert user.password_hash != "segredo123"
    assert Pbkdf2.verify_pass("segredo123", user.password_hash)
    assert get_session(conn, :user_id) == user.id
  end

  test "login válido identifica o usuário e logout limpa a sessão", %{conn: conn, jose: jose} do
    conn =
      post(conn, "/sessions", %{
        "session" => %{"username" => "jose", "password" => "senha123"}
      })

    assert redirected_to(conn) == "/"
    assert get_session(conn, :user_id) == jose.id

    conn = conn |> recycle() |> delete("/sessions")
    assert redirected_to(conn) == "/"
    assert get_session(conn, :user_id) == nil
  end

  test "cadastro inválido não devolve a senha no HTML", %{conn: conn} do
    conn =
      post(conn, "/users", %{
        "user" => %{"name" => "Max", "username" => "max", "password" => "z4P"}
      })

    body = html_response(conn, 422)
    assert body =~ "Register"
    refute body =~ ~s(value="z4P")
    assert get_session(conn, :user_id) == nil
  end

  test "login inválido não autentica", %{conn: conn} do
    conn =
      post(conn, "/sessions", %{
        "session" => %{"username" => "jose", "password" => "senha-incorreta"}
      })

    assert html_response(conn, 422) =~ "Invalid username or password"
    assert get_session(conn, :user_id) == nil
  end
end
