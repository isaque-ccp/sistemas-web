defmodule Rumbl.Multimedia do
  alias Rumbl.Multimedia.Video

  def list_videos do
    [
      %Video{id: "1", title: "Introdução ao Elixir", url: "https://www.youtube.com/watch?v=lxYFOM3UJzo"},
      %Video{id: "2", title: "Phoenix Framework", url: "https://www.youtube.com/watch?v=bk3icU8iIto"},
      %Video{id: "3", title: "LiveView na Prática", url: "https://www.youtube.com/watch?v=MZvmYaFkNJI"}
    ]
  end

  def get_video(id) do
    Enum.find(list_videos(), fn video -> video.id == id end)
  end
end
