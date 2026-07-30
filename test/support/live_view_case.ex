defmodule FullStackChallengeWeb.LiveViewCase do
  @moduledoc """
  Test case for LiveView tests that do not require database access.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      @endpoint FullStackChallengeWeb.Endpoint

      use FullStackChallengeWeb, :verified_routes

      import Plug.Conn
      import Phoenix.ConnTest
      import Phoenix.LiveViewTest
      import FullStackChallengeWeb.LiveViewCase
    end
  end

  setup _tags do
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
