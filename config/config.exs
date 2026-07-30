# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :full_stack_challenge,
  generators: [timestamp_type: :utc_datetime],
  planet_gravities: %{
    earth: 9.807,
    moon: 1.62,
    mars: 3.711
  },
  fuel_formulas: %{
    launch: %{multiplier: 0.042, offset: 33},
    land: %{multiplier: 0.033, offset: 42}
  },
  mission_presets: [
    apollo_11: %{
      name: "Apollo 11",
      mass: 28_801,
      steps: [
        %{action: :launch, planet: :earth},
        %{action: :land, planet: :moon},
        %{action: :launch, planet: :moon},
        %{action: :land, planet: :earth}
      ]
    },
    mars: %{
      name: "Mars",
      mass: 14_606,
      steps: [
        %{action: :launch, planet: :earth},
        %{action: :land, planet: :mars},
        %{action: :launch, planet: :mars},
        %{action: :land, planet: :earth}
      ]
    },
    passenger: %{
      name: "Passenger",
      mass: 75_432,
      steps: [
        %{action: :launch, planet: :earth},
        %{action: :land, planet: :moon},
        %{action: :launch, planet: :moon},
        %{action: :land, planet: :mars},
        %{action: :launch, planet: :mars},
        %{action: :land, planet: :earth}
      ]
    }
  ]

# Configure the endpoint
config :full_stack_challenge, FullStackChallengeWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: FullStackChallengeWeb.ErrorHTML, json: FullStackChallengeWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: FullStackChallenge.PubSub,
  live_view: [signing_salt: "V5/ASEkc"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :full_stack_challenge, FullStackChallenge.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  full_stack_challenge: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.0",
  full_stack_challenge: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
