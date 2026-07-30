# FullStackChallenge

A fuel estimator for space travel, built with Phoenix LiveView.

You enter the mass of a spacecraft and build a flight path out of launch and
landing steps across Earth, the Moon and Mars. The required fuel is
recalculated on every change, both per step and as a total.

Fuel adds mass, so the fuel needed for a step is calculated recursively: the
fuel for a given mass requires its own fuel, until the additional amount
rounds down to zero or less.

## Requirements

* Elixir 1.17 or newer
* Erlang/OTP 26 or newer

No database is required. The app keeps all state in the LiveView process, so
there is nothing to install or migrate.

## Running the app

```bash
mix setup
mix phx.server
```

Then visit [localhost:4000](http://localhost:4000).

`mix setup` fetches dependencies and installs and builds the Tailwind and
esbuild assets. To run the server inside an IEx session instead, use
`iex -S mix phx.server`.

## Running the tests

```bash
mix test
```

To run a single file, or to re-run only the tests that failed last time:

```bash
mix test test/full_stack_challenge/space_travel/fuel_calculator_test.exs
mix test --failed
```

Before committing, run the full check. It compiles with warnings as errors,
removes unused dependency locks, formats the code and runs the test suite:

```bash
mix precommit
```

## Project layout

* `lib/full_stack_challenge/space_travel.ex` is the context, and the only
  module the web layer talks to.
* `lib/full_stack_challenge/space_travel/fuel_calculator.ex` holds the pure
  calculation. It has no dependency on Phoenix or Ecto.
* `lib/full_stack_challenge/space_travel/flight_plan.ex` and its `Step` define
  embedded Ecto schemas. They give changeset validation for the form without
  any database.
* `lib/full_stack_challenge_web/live/fuel_estimator_live.ex` is the LiveView.
* `lib/full_stack_challenge_web/components/fuel_estimator_components.ex` holds
  the estimator specific function components.

## Configuration

The gravity of each planet, the constants of the two fuel formulas and the
example flight paths shown in the UI all live in `config/config.exs` under the
`:full_stack_challenge` key. Adding a preset or adjusting a formula does not
require touching the calculation code.

Planets are a fixed set because they are typed as an `Ecto.Enum` on the step
schema, so adding one means updating both the config and that schema.
