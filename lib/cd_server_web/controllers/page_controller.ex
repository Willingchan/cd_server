defmodule CdServerWeb.PageController do
  use CdServerWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
