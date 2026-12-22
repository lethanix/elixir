defmodule Servy.Plugins do
  require Logger
  alias Servy.Conv

  def track(%Conv{status: 404, path: path} = conv) do
    Logger.warning("WARN: #{path} is not a known post")
    conv
  end

  def track(%Conv{} = conv), do: conv

  def rewrite_post_path(%Conv{path: "/blog"} = conv) do
    %{conv | path: "/posts"}
  end

  def rewrite_post_path(%Conv{} = conv), do: conv

  def rewrite_linux_id_path(%Conv{path: "/linux?id=" <> id} = conv) do
    %{conv | path: "/linux/#{id}"}
  end

  def rewrite_linux_id_path(%Conv{} = conv), do: conv

  def rewrite_post_id_path(%Conv{path: "/posts?id=" <> id} = conv) do
    %{conv | path: "/posts/#{id}"}
  end

  def rewrite_post_id_path(%Conv{} = conv), do: conv

  def log(%Conv{} = conv), do: IO.inspect(conv)
end
