defmodule Servy.Handler do
  @moduledoc "Handles HTTP request for a blog site"

  @pages_path Path.expand("../../pages", __DIR__)

  import Servy.Plugins,
    only: [
      rewrite_post_path: 1,
      rewrite_post_id_path: 1,
      rewrite_linux_id_path: 1,
      log: 1,
      track: 1
    ]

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

  def emojify(%{status: 200, resp_body: resp_body} = conv) do
    %{conv | resp_body: "🎉 " <> resp_body}
  end

  def emojify(conv), do: conv

  def parse(request) do
    [method, path, _] =
      request
      |> String.split("\n")
      |> List.first()
      |> String.split(" ")

    %{method: method, path: path, status: nil, resp_body: ""}
  end

  def route(%{method: "GET", path: "/linux"} = conv) do
    %{conv | status: 200, resp_body: "Fedora, NixOS, Gentoo"}
  end

  def route(%{method: "GET", path: "/bsd"} = conv) do
    %{conv | status: 200, resp_body: "FreeBSD, OpenBSD, NetBSD"}
  end

  def route(%{method: "GET", path: "/linux/" <> id} = conv) do
    %{conv | status: 200, resp_body: "/linux/#{id}"}
  end

  def route(%{method: "DELETE", path: "/linux/" <> id} = conv) do
    %{conv | status: 403, resp_body: "Deleting a post is forbidden"}
  end

  def route(%{method: "GET", path: "/about"} = conv) do
    @pages_path
    |> Path.join("about.html")
    |> File.read()
    |> handle_file(conv)
  end

  # TODO: Change to POST
  def route(%{method: "GET", path: "/posts/new"} = conv) do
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

  def handle_file({:ok, content}, conv) do
    %{conv | status: 200, resp_body: content}
  end

  def handle_file({:error, :enoent}, conv) do
    %{conv | status: 404, resp_body: "File not found!"}
  end

  def handle_file({:error, reason}, conv) do
    %{conv | status: 500, resp_body: "File error: #{reason}"}
  end

  def route(%{path: path} = conv) do
    %{conv | status: 404, resp_body: "Nothing in there"}
  end

  def format_response(conv) do
    """
    HTTP/1.1 #{conv.status} #{status_code(conv.status)}
    Content-Type: text/html
    Content-Length: #{byte_size(conv.resp_body)}

    #{conv.resp_body}
    """
  end

  defp status_code(code) do
    %{
      200 => "OK",
      201 => "Created",
      401 => "Unauthorized",
      403 => "Forbidden",
      404 => "Not Found",
      500 => "Internal Server Error"
    }[code]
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
