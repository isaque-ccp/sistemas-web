defmodule RumblWeb.SessionController do
  use RumblWeb, :controller

  alias Rumbl.Accounts
  alias RumblWeb.Auth

  def new(conn, _params), do: render(conn, :new)

  def create(conn, %{"session" => %{"username" => username, "password" => password}}) do
    case Accounts.authenticate_by_username_and_pass(username, password) do
      {:ok, user} ->
        conn |> Auth.login(user) |> put_flash(:info, "Welcome back!") |> redirect(to: ~p"/")

      {:error, :unauthorized} ->
        invalid_login(conn)
    end
  end

  def create(conn, _params), do: invalid_login(conn)

  def delete(conn, _params), do: conn |> Auth.logout() |> redirect(to: ~p"/")

  defp invalid_login(conn) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_flash(:error, "Invalid username or password")
    |> render(:new)
  end
end
