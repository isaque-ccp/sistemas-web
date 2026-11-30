defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase, async: true

  test "GET /users lista os usuários", %{conn: conn} do
    html = conn |> get(~p"/users") |> html_response(200)
    assert html =~ "Listing Users"
    assert html =~ "Bruce"
  end

  test "GET /users/:id mostra um usuário", %{conn: conn} do
    assert conn |> get(~p"/users/1") |> html_response(200) =~ "José"
  end
end
