defmodule FullStackChallengeWeb.FuelEstimatorLive do
  use FullStackChallengeWeb, :live_view

  alias FullStackChallenge.SpaceTravel
  alias FullStackChallenge.SpaceTravel.FlightPlan
  alias FullStackChallenge.SpaceTravel.FlightPlan.Step

  @impl true
  def mount(_params, _session, socket) do
    flight_plan = SpaceTravel.default_flight_plan()
    changeset = SpaceTravel.change_flight_plan(flight_plan)

    {:ok,
     socket
     |> assign(:page_title, "Fuel Estimator")
     |> assign(:presets, SpaceTravel.presets())
     |> assign_form(changeset)}
  end

  @impl true
  def handle_event("validate", %{"flight_plan" => params}, socket) do
    changeset =
      socket.assigns.flight_plan
      |> SpaceTravel.change_flight_plan(params)
      |> Map.put(:action, :validate)

    {:noreply, assign_form(socket, changeset)}
  end

  def handle_event("apply-preset", %{"preset" => preset_id}, socket) do
    flight_plan = SpaceTravel.flight_plan_from_preset(String.to_existing_atom(preset_id))
    changeset = SpaceTravel.change_flight_plan(flight_plan)

    {:noreply, assign_form(socket, changeset)}
  end

  def handle_event("add-step", _params, socket) do
    %FlightPlan{} = flight_plan = socket.assigns.flight_plan

    steps =
      flight_plan.steps ++
        [%Step{id: Ecto.UUID.generate(), action: :launch, planet: :earth}]

    changeset =
      %{flight_plan | steps: steps}
      |> SpaceTravel.change_flight_plan(%{})

    {:noreply, assign_form(socket, changeset)}
  end

  def handle_event("remove-step", %{"id" => step_id}, socket) do
    %FlightPlan{} = flight_plan = socket.assigns.flight_plan
    steps = Enum.reject(flight_plan.steps, &(&1.id == step_id))

    changeset =
      %{flight_plan | steps: steps}
      |> SpaceTravel.change_flight_plan(%{})

    {:noreply, assign_form(socket, changeset)}
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    result =
      case SpaceTravel.calculate_fuel(changeset) do
        {:ok, result} -> result
        _ -> nil
      end

    socket
    |> assign(:flight_plan, Ecto.Changeset.apply_changes(changeset))
    |> assign(:result, result)
    |> assign(:form, to_form(changeset, as: :flight_plan))
  end
end
