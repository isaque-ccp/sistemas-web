defmodule Rumbl.Accounts do
  alias Rumbl.Accounts.User
  alias Rumbl.Repo

  def list_users, do: Repo.all(User)
  def get_user!(id), do: Repo.get!(User, id)
  def get_user(id) when is_integer(id), do: Repo.get(User, id)
  def get_user(_), do: nil
  def get_user_by_username(username), do: Repo.get_by(User, username: username)

  def change_registration(user, attrs \\ %{}), do: User.registration_changeset(user, attrs)
  def change_user(user, attrs \\ %{}), do: User.changeset(user, attrs)

  def register_user(attrs), do: %User{} |> change_registration(attrs) |> Repo.insert()

  def update_user(user, attrs), do: user |> change_user(attrs) |> Repo.update()

  def authenticate_by_username_and_pass(username, password)
      when is_binary(username) and is_binary(password) do
    with %User{} = user <- get_user_by_username(String.trim(username)),
         true <- Pbkdf2.verify_pass(password, user.password_hash) do
      {:ok, user}
    else
      nil ->
        Pbkdf2.no_user_verify()
        {:error, :unauthorized}

      false ->
        {:error, :unauthorized}
    end
  end

  def authenticate_by_username_and_pass(_, _), do: {:error, :unauthorized}
end
