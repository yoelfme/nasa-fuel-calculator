defmodule FullStackChallenge.SpaceTravel.FlightPlan do
  @moduledoc false
  use Ecto.Schema
  import Ecto.Changeset

  alias FullStackChallenge.SpaceTravel.FlightPlan.Step

  @primary_key false

  embedded_schema do
    field :mass, :integer
    embeds_many :steps, Step, on_replace: :delete
  end

  def changeset(flight_plan, attrs) do
    flight_plan
    |> cast(attrs, [:mass])
    |> cast_embed(:steps, with: &Step.changeset/2)
    |> validate_required([:mass])
    |> validate_number(:mass, greater_than: 0)
  end
end
