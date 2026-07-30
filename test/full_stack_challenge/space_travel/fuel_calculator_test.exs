defmodule FullStackChallenge.SpaceTravel.FuelCalculatorTest do
  use ExUnit.Case, async: true

  alias FullStackChallenge.SpaceTravel.FuelCalculator

  describe "fuel_for_step/3" do
    test "calculates recursive landing fuel for Apollo 11 on Earth" do
      assert {:ok, 13_447} = FuelCalculator.fuel_for_step(:land, :earth, 28_801)
    end

    test "returns zero fuel when base fuel is non-positive" do
      assert {:ok, 0} = FuelCalculator.fuel_for_step(:land, :earth, 100)
    end
  end

  describe "calculate/2" do
    test "calculates Apollo 11 mission" do
      steps = [
        %{action: :launch, planet: :earth},
        %{action: :land, planet: :moon},
        %{action: :launch, planet: :moon},
        %{action: :land, planet: :earth}
      ]

      assert {:ok, %{total: 51_898, per_step: per_step}} =
               FuelCalculator.calculate(28_801, steps)

      assert per_step == [32_988, 2_462, 3_001, 13_447]
    end

    test "calculates Mars mission" do
      steps = [
        %{action: :launch, planet: :earth},
        %{action: :land, planet: :mars},
        %{action: :launch, planet: :mars},
        %{action: :land, planet: :earth}
      ]

      assert {:ok, %{total: 33_388}} = FuelCalculator.calculate(14_606, steps)
    end

    test "calculates Passenger mission" do
      steps = [
        %{action: :launch, planet: :earth},
        %{action: :land, planet: :moon},
        %{action: :launch, planet: :moon},
        %{action: :land, planet: :mars},
        %{action: :launch, planet: :mars},
        %{action: :land, planet: :earth}
      ]

      assert {:ok, %{total: 212_161}} = FuelCalculator.calculate(75_432, steps)
    end

    test "returns zero total for empty path" do
      assert {:ok, %{total: 0, per_step: []}} = FuelCalculator.calculate(28_801, [])
    end
  end
end
