defmodule FullStackChallenge.SpaceTravel.FuelCalculator do
  @moduledoc """
  Pure fuel calculation for interplanetary travel.

  Fuel for each step is computed recursively: fuel adds mass, which requires
  more fuel, until the additional fuel needed is zero or negative.

  Steps are processed in reverse order because fuel required for later steps
  must be carried as mass by earlier steps.

  Planet gravities and formula coefficients come from application config.
  """

  @doc """
  Returns the list of supported planets with their gravities.
  """
  @spec planets() :: [{atom(), float()}]
  def planets do
    Enum.map(gravities(), fn {planet, gravity} -> {planet, gravity} end)
  end

  @doc """
  Calculates total fuel and per-step fuel for a flight path.

  Returns `{:ok, %{total: integer, per_step: [integer]}}` or `{:error, reason}`.
  """
  @spec calculate(integer(), [map()]) :: {:ok, map()} | {:error, atom()}
  def calculate(mass, steps) when is_integer(mass) and mass > 0 and is_list(steps) do
    case Enum.reduce_while(Enum.reverse(steps), {mass, []}, &accumulate_step/2) do
      {:error, reason} ->
        {:error, reason}

      {_, per_step} ->
        {:ok, finalize_result(per_step)}
    end
  end

  def calculate(_mass, _steps), do: {:error, :invalid_input}

  @doc """
  Calculates fuel for a single launch or land action at a given mass.
  """
  @spec fuel_for_step(atom(), atom(), integer()) :: {:ok, integer()} | {:error, atom()}
  def fuel_for_step(action, planet, mass)
      when action in [:launch, :land] and is_integer(mass) and mass > 0 do
    case Map.fetch(gravities(), planet) do
      {:ok, gravity} ->
        {:ok, recursive_fuel(mass, action, gravity)}

      :error ->
        {:error, :unknown_planet}
    end
  end

  def fuel_for_step(_action, _planet, _mass), do: {:error, :invalid_input}

  defp accumulate_step(%{action: action, planet: planet}, {mass, per_step}) do
    case fuel_for_step(action, planet, mass) do
      {:ok, fuel} ->
        {:cont, {mass + fuel, [fuel | per_step]}}

      {:error, reason} ->
        {:halt, {:error, reason}}
    end
  end

  defp finalize_result(per_step) do
    %{total: Enum.sum(per_step), per_step: per_step}
  end

  defp recursive_fuel(mass, action, gravity, acc \\ 0) do
    case base_fuel(mass, action, gravity) do
      fuel when fuel <= 0 -> acc
      fuel -> recursive_fuel(fuel, action, gravity, acc + fuel)
    end
  end

  defp base_fuel(mass, action, gravity) do
    %{multiplier: multiplier, offset: offset} = formula(action)
    floor(mass * gravity * multiplier - offset)
  end

  defp gravities do
    Application.fetch_env!(:full_stack_challenge, :planet_gravities)
  end

  defp formula(action) do
    :full_stack_challenge
    |> Application.fetch_env!(:fuel_formulas)
    |> Map.fetch!(action)
  end
end
