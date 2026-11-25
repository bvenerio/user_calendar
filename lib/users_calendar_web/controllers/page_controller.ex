defmodule UsersCalendarWeb.PageController do
  use UsersCalendarWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
