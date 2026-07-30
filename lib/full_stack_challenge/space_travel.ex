defmodule FullStackChallenge.SpaceTravel do
  @moduledoc """
  Context for spacecraft fuel estimation across planetary flight paths.

  Calculation is pure and stateless — the LiveView process holds UI state.
  Mission presets are loaded from application config.
  """

  alias FullStackChallenge.SpaceTravel.FlightPlan
  alias FullStackChallenge.SpaceTravel.FuelCalculator

  @doc """
  Returns the list of available mission presets from config.
  """
  @spec presets() :: [map()]
  def presets do
    Enum.map(mission_presets(), fn {id, preset} ->
      Map.put(preset, :id, id)
    end)
  end

  @doc """
  Returns a preset by id.
  """
  @spec preset(atom()) :: map() | nil
  def preset(id), do: Keyword.get(mission_presets(), id)

  @doc """
  Returns supported planets.
  """
  @spec planets() :: [{atom(), float()}]
  def planets, do: FuelCalculator.planets()

  @doc """
  Builds a changeset for a flight plan.
  """
  @spec change_flight_plan(FlightPlan.t(), map()) :: Ecto.Changeset.t()
  def change_flight_plan(%FlightPlan{} = flight_plan, attrs \\ %{}) do
    FlightPlan.changeset(flight_plan, attrs)
  end

  @doc """
  Calculates fuel for a valid flight plan changeset.
  """
  @spec calculate_fuel(Ecto.Changeset.t()) :: {:ok, map()} | {:error, term()}
  def calculate_fuel(%Ecto.Changeset{valid?: true} = changeset) do
    %{mass: mass, steps: steps} = Ecto.Changeset.apply_changes(changeset)
    FuelCalculator.calculate(mass, steps)
  end

  def calculate_fuel(_changeset), do: {:error, :invalid_flight_plan}

  @doc """
  Builds a new flight plan struct from a preset id.
  """
  @spec flight_plan_from_preset(atom()) :: FlightPlan.t()
  def flight_plan_from_preset(id) do
    preset = preset(id) || raise ArgumentError, "unknown preset: #{inspect(id)}"

    %FlightPlan{
      mass: preset.mass,
      steps:
        Enum.map(preset.steps, fn step_attrs ->
          step_attrs
          |> Map.put(:id, Ecto.UUID.generate())
          |> then(&struct(FlightPlan.Step, &1))
        end)
    }
  end

  @doc """
  Returns the default Apollo 11 flight plan.
  """
  @spec default_flight_plan() :: FlightPlan.t()
  def default_flight_plan, do: flight_plan_from_preset(:apollo_11)

  defp mission_presets do
    Application.fetch_env!(:full_stack_challenge, :mission_presets)
  end
end
