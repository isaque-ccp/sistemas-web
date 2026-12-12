defmodule RumblWeb.UserController do
  use RumblWeb, :controller

  alias Rumbl.Accounts
  alias Rumbl.Accounts.User
  alias RumblWeb.Auth

  plug :authenticate when action in [:index, :show, :edit, :update]
  plug :authorize_user when action in [:edit, :update]

  def index(conn, _params), do: render(conn, :index, users: Accounts.list_users())
  def show(conn, %{"id" => id}), do: render(conn, :show, user: Accounts.get_user!(id))

  def new(conn, _params) do
    render(conn, :new, changeset: Accounts.change_registration(%User{}))
  end

  def create(conn, %{"user" => params}) when is_map(params) do
    case Accounts.register_user(params) do
      {:ok, user} ->
        conn |> Auth.login(user) |> put_flash(:info, "User created") |> redirect(to: ~p"/users")

      {:error, changeset} ->
        conn |> put_status(:unprocessable_entity) |> render(:new, changeset: changeset)
    end
  end

  def create(conn, _params), do: create(conn, %{"user" => %{}})

  def edit(conn, _params) do
    render(conn, :edit, changeset: Accounts.change_user(conn.assigns.current_user))
  end

  def update(conn, %{"user" => params}) when is_map(params) do
    case Accounts.update_user(conn.assigns.current_user, params) do
      {:ok, user} ->
        conn |> put_flash(:info, "Profile updated") |> redirect(to: ~p"/users/#{user.id}")

      {:error, changeset} ->
        conn |> put_status(:unprocessable_entity) |> render(:edit, changeset: changeset)
    end
  end

  def update(conn, _params), do: conn |> put_status(:bad_request) |> edit(%{})

  defp authenticate(%{assigns: %{current_user: %User{}}} = conn, _opts), do: conn

  defp authenticate(conn, _opts) do
    conn
    |> put_flash(:error, "You must be logged in to access that page")
    |> redirect(to: ~p"/")
    |> halt()
  end

  defp authorize_user(conn, _opts) do
    if conn.params["id"] == to_string(conn.assigns.current_user.id) do
      conn
    else
      conn
      |> put_flash(:error, "You cannot edit other users")
      |> redirect(to: ~p"/")
      |> halt()
    end
  end
end
