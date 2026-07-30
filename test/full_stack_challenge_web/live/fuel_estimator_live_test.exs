defmodule FullStackChallengeWeb.FuelEstimatorLiveTest do
  use FullStackChallengeWeb.LiveViewCase, async: true

  describe "Fuel Estimator" do
    test "renders the estimator card", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert has_element?(view, "#fuel-estimator-card")
      assert has_element?(view, "#fuel-estimator-form")
      assert has_element?(view, "#total-fuel", "51,898")
    end

    test "updates total fuel when mass changes", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      view
      |> form("#fuel-estimator-form", %{
        "flight_plan" => %{"mass" => "1000"}
      })
      |> render_change()

      assert has_element?(view, "#total-fuel")
      refute has_element?(view, "#total-fuel", "51,898")
    end

    test "shows validation error for invalid mass", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      html =
        view
        |> form("#fuel-estimator-form", %{
          "flight_plan" => %{"mass" => "-5"}
        })
        |> render_change()

      assert html =~ "must be greater than 0"
      assert has_element?(view, "#total-fuel", "—")
    end

    test "applies preset missions", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      view |> element("#preset-mars") |> render_click()

      assert has_element?(view, "#total-fuel", "33,388")
    end

    test "adds a new step without removing existing ones", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      view |> element("#add-step-button") |> render_click()

      assert has_element?(view, "#flight-summary", "5 steps")
      assert has_element?(view, "#total-fuel")
      refute has_element?(view, "#total-fuel", "—")
    end

    test "removes a step", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/")

      [step_id] =
        html
        |> LazyHTML.from_fragment()
        |> LazyHTML.query("[id^=step-remove-]")
        |> LazyHTML.attribute("id")
        |> Enum.take(1)
        |> Enum.map(&String.replace_prefix(&1, "step-remove-", ""))

      view |> element("#step-remove-#{step_id}") |> render_click()

      assert has_element?(view, "#flight-summary", "3 steps")
    end
  end
end
