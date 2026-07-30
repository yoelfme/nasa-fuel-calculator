defmodule FullStackChallenge.SpaceTravelTest do
  use ExUnit.Case, async: true

  alias FullStackChallenge.SpaceTravel
  alias FullStackChallenge.SpaceTravel.FlightPlan

  describe "change_flight_plan/2" do
    test "validates required positive mass" do
      changeset = SpaceTravel.change_flight_plan(%FlightPlan{}, %{})

      refute changeset.valid?
      assert "can't be blank" in errors_on(changeset).mass

      changeset =
        SpaceTravel.change_flight_plan(%FlightPlan{}, %{"mass" => "0"})

      refute changeset.valid?
      assert "must be greater than 0" in errors_on(changeset).mass
    end

    test "validates step action and planet" do
      changeset =
        SpaceTravel.change_flight_plan(%FlightPlan{}, %{
          "mass" => "1000",
          "steps" => [%{"action" => "launch", "planet" => "earth"}]
        })

      assert changeset.valid?
    end

    test "rejects invalid step values" do
      changeset =
        SpaceTravel.change_flight_plan(%FlightPlan{}, %{
          "mass" => "1000",
          "steps" => [%{"action" => "warp", "planet" => "jupiter"}]
        })

      refute changeset.valid?
    end
  end

  describe "calculate_fuel/1" do
    test "returns fuel result for valid changeset" do
      changeset =
        SpaceTravel.change_flight_plan(SpaceTravel.default_flight_plan(), %{
          "mass" => "28801"
        })

      assert {:ok, %{total: 51_898}} = SpaceTravel.calculate_fuel(changeset)
    end

    test "returns error for invalid changeset" do
      changeset = SpaceTravel.change_flight_plan(%FlightPlan{}, %{})

      assert {:error, :invalid_flight_plan} = SpaceTravel.calculate_fuel(changeset)
    end
  end

  describe "presets/0" do
    test "includes all mission presets" do
      names = SpaceTravel.presets() |> Enum.map(& &1.name)

      assert names == ["Apollo 11", "Mars", "Passenger"]
    end
  end

  defp errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
