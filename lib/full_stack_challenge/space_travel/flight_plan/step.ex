defmodule FullStackChallenge.SpaceTravel.FlightPlan.Step do
  @moduledoc false
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}

  embedded_schema do
    field :action, Ecto.Enum, values: [:launch, :land]
    field :planet, Ecto.Enum, values: [:earth, :moon, :mars]
  end

  def changeset(step, attrs) do
    step
    |> cast(attrs, [:action, :planet])
    |> validate_required([:action, :planet])
  end
end
