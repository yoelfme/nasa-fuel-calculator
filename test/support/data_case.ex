defmodule FullStackChallenge.DataCase do
  @moduledoc """
  Test helpers for domain/data code.

  This app omits the database; sandbox helpers are no-ops so existing
  ConnCase/DataCase wiring keeps working without Postgres.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      import Ecto
      import Ecto.Changeset
      import FullStackChallenge.DataCase
    end
  end

  setup _tags do
    :ok
  end

  @doc """
  No-op sandbox setup — the Repo is not started.
  """
  def setup_sandbox(_tags), do: :ok

  @doc """
  A helper that transforms changeset errors into a map of messages.
  """
  def errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      Regex.replace(~r"%{(\w+)}", message, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
