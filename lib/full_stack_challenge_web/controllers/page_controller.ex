defmodule FullStackChallengeWeb.PageController do
  use FullStackChallengeWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
