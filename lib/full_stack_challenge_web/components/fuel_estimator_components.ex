defmodule FullStackChallengeWeb.FuelEstimatorComponents do
  @moduledoc false
  use Phoenix.Component

  attr :field, Phoenix.HTML.FormField, required: true

  def action_toggle(assigns) do
    assigns = assign(assigns, :options, [{:launch, "Launch"}, {:land, "Land"}])

    ~H"""
    <div class="inline-flex w-fit shrink-0 gap-0.5 rounded-lg border border-base-300 p-0.5">
      <label
        :for={{action, label} <- @options}
        for={"#{@field.id}-#{action}"}
        class={[
          "cursor-pointer select-none rounded-md px-3 py-1 text-sm",
          if(selected?(@field.value, action),
            do: "bg-primary/15 font-medium text-primary",
            else: "text-base-content/60 hover:text-base-content"
          )
        ]}
      >
        <input
          type="radio"
          id={"#{@field.id}-#{action}"}
          name={@field.name}
          value={action}
          checked={selected?(@field.value, action)}
          class="hidden"
        />
        {label}
      </label>
    </div>
    """
  end

  defp selected?(value, action), do: to_string(value) == to_string(action)

  attr :field, Phoenix.HTML.FormField, required: true
  attr :options, :list, required: true

  def planet_select(assigns) do
    ~H"""
    <select
      id={@field.id}
      name={@field.name}
      class="select select-sm w-28 shrink-0 border-0 bg-base-300 text-sm"
    >
      {Phoenix.HTML.Form.options_for_select(@options, @field.value)}
    </select>
    """
  end

  def format_number(number) when is_integer(number) do
    number
    |> Integer.to_string()
    |> String.graphemes()
    |> Enum.reverse()
    |> Enum.chunk_every(3)
    |> Enum.join(",")
    |> String.reverse()
  end

  def planet_options do
    [
      {"Earth", "earth"},
      {"Moon", "moon"},
      {"Mars", "mars"}
    ]
  end
end
