defmodule Servy.Plugins do
  require Logger

  def track(%{status: 404, path: path} = conv) do
    Logger.warning("WARN: #{path} is not a known post")
    conv
  end

  def track(conv), do: conv

  def rewrite_post_path(%{path: "/blog"} = conv) do
    %{conv | path: "/posts"}
  end

  def rewrite_post_path(conv), do: conv

  def rewrite_linux_id_path(%{path: "/linux?id=" <> id} = conv) do
    %{conv | path: "/linux/#{id}"}
  end

  def rewrite_linux_id_path(conv), do: conv

  def rewrite_post_id_path(%{path: "/posts?id=" <> id} = conv) do
    %{conv | path: "/posts/#{id}"}
  end

  def rewrite_post_id_path(conv), do: conv

  def log(conv), do: IO.inspect(conv)
end
