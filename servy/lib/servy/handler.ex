defmodule Servy.Handler do
  @moduledoc "Handles HTTP request for a blog site"

  # @pages_path Path.expand("../../pages", __DIR__)
  @pages_path Path.expand("pages", File.cwd!())

  alias Servy.Conv

  import Servy.Plugins,
    only: [
      rewrite_post_path: 1,
      rewrite_post_id_path: 1,
      rewrite_linux_id_path: 1,
      log: 1,
      track: 1
    ]

  import Servy.Parser, only: [parse: 1]

  import Servy.FileHandler, only: [handle_file: 2]

  def handle(request) do
    request
    |> parse
    |> rewrite_post_path
    |> rewrite_post_id_path
    |> rewrite_linux_id_path
    |> log
    |> route
    |> track
    |> emojify
    |> format_response
  end

  def emojify(%Conv{status: 200, resp_body: resp_body} = conv) do
    %Conv{conv | resp_body: "🎉 " <> resp_body}
  end

  def emojify(%Conv{} = conv), do: conv

  def route(%Conv{method: "GET", path: "/linux"} = conv) do
    %Conv{conv | status: 200, resp_body: "Fedora, NixOS, Gentoo"}
  end

  def route(%Conv{method: "GET", path: "/bsd"} = conv) do
    %Conv{conv | status: 200, resp_body: "FreeBSD, OpenBSD, NetBSD"}
  end

  def route(%Conv{method: "GET", path: "/linux/" <> id} = conv) do
    %Conv{conv | status: 200, resp_body: "/linux/#{id}"}
  end

  def route(%Conv{method: "DELETE", path: "/linux/" <> id} = conv) do
    %Conv{conv | status: 403, resp_body: "Deleting post #{id} is forbidden"}
  end

  def route(%Conv{method: "GET", path: "/about"} = conv) do
    @pages_path
    |> Path.join("about.html")
    |> File.read()
    |> handle_file(conv)
  end

  # Converstation inputs -> name=Gatus&tag=monitoring
  def route(%Conv{method: "POST", path: "/posts/new"} = conv) do
    %{conv | status: 201, resp_body: "Created a new #{conv.params["tag"]} post called #{conv.params["name"]}!"}
  end

  def route(%Conv{method: "GET", path: "/posts/new"} = conv) do
    @pages_path
    |> Path.join("form.html")
    |> File.read()
    |> handle_file(conv)
  end

  #   def route(%{method: "GET", path: "/pages/" <> html_file} = conv) do
  #     @pages_path
  #     |> Path.join(html_file <> ".html")
  #     |> File.read()
  #     |> handle_file(conv)
  #   end

  def route(%Conv{path: path} = conv) do
    %Conv{conv | status: 404, resp_body: "Nothing in there" <> path}
  end

  def format_response(%Conv{} = conv) do
    """
    HTTP/1.1 #{Conv.full_status(conv)}
    Content-Type: text/html
    Content-Length: #{byte_size(conv.resp_body)}

    #{conv.resp_body}
    """
  end
end

request = """
GET /linux HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

request = """
GET /bsd HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

request = """
GET /lost HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

request = """
DELETE /linux/3 HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

request = """
GET /linux?id=1 HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

# Serve about page
request = """
GET /about HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

# Serve form page
request = """
GET /posts/new HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*

"""

response = Servy.Handler.handle(request)

IO.puts(response)

# Post the form
# Content-Type: multipart/form-data => empty param map
request = """
POST /posts/new HTTP/1.1
Host: example.com
User-Agent: ExampleBrowser/1.0
Accept: */*
Content-Type: application/x-www-form-urlencoded

name=Gatus&tag=monitoring
"""

response = Servy.Handler.handle(request)

IO.puts(response)
