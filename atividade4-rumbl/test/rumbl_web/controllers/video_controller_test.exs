defmodule RumblWeb.VideoControllerTest do
  use RumblWeb.ConnCase, async: true

  test "GET /videos lista os vídeos", %{conn: conn} do
    html = conn |> get(~p"/videos") |> html_response(200)
    assert html =~ "Listing Videos"
    assert html =~ "Introdução ao Elixir"
    assert html =~ "Phoenix Framework"
  end

  test "GET /videos/:id mostra um vídeo", %{conn: conn} do
    html = conn |> get(~p"/videos/1") |> html_response(200)
    assert html =~ "Showing Video"
    assert html =~ "Introdução ao Elixir"
  end

  test "GET /videos/:id inexistente retorna 404", %{conn: conn} do
    assert conn |> get(~p"/videos/999") |> html_response(404)
  end
end
