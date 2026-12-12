defmodule RumblWeb.Layouts do
  use RumblWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_user, :map, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <header class="site-header">
      <a href={~p"/"}><strong>Rumbl</strong></a>
      <nav aria-label="Main navigation">
        <%= if @current_user do %>
          <span>{@current_user.name}</span>
          <.link href={~p"/users"}>Users</.link>
          <.link href={~p"/users/#{@current_user.id}/edit"}>My profile</.link>
          <.form for={%{}} as={:logout} action={~p"/sessions"} method="delete">
            <button type="submit">Log out</button>
          </.form>
        <% else %>
          <.link href={~p"/users/new"}>Register</.link>
          <.link href={~p"/sessions/new"}>Log in</.link>
        <% end %>
      </nav>
    </header>
    <main class="content">
      <p :if={message = Phoenix.Flash.get(@flash, :info)} role="status">{message}</p>
      <p :if={message = Phoenix.Flash.get(@flash, :error)} role="alert">{message}</p>
      {render_slot(@inner_block)}
    </main>
    """
  end
end
