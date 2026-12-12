defmodule RumblWeb.Auth do
  import Plug.Conn
  alias Rumbl.Accounts

  def init(opts), do: opts

  def call(conn, _opts) do
    assign(conn, :current_user, Accounts.get_user(get_session(conn, :user_id)))
  end

  def login(conn, user) do
    conn
    |> configure_session(renew: true)
    |> clear_session()
    |> put_session(:user_id, user.id)
    |> assign(:current_user, user)
  end

  def logout(conn), do: conn |> clear_session() |> configure_session(drop: true)
end
