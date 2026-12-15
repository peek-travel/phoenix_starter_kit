# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :phoenix_starter_kit,
  ecto_repos: [PhoenixStarterKit.Repo],
  generators: [timestamp_type: :utc_datetime_usec]

config :phoenix_starter_kit, :generators, binary_id: true

config :phoenix_starter_kit, PhoenixStarterKit.Repo, migration_timestamps: [type: :utc_datetime_usec]

# Configures the endpoint
config :phoenix_starter_kit, PhoenixStarterKitWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: PhoenixStarterKitWeb.ErrorHTML, json: PhoenixStarterKitWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: PhoenixStarterKit.PubSub,
  live_view: [signing_salt: "E2ajFMP6"]

# Configures the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.28.2",
  phoenix_starter_kit: [
    args: ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/*),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ],
  widget_extension: [
    args: ~w(js/widget_extension.ts --target=es2017 --outfile=../priv/static/assets/widget_extension.js),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.5",
  phoenix_starter_kit: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__)
  ]

# Configures Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

config :sentry, client: PhoenixStarterKit.SentryFinchClient

# Do not log the values of these request params. Each entry matches every
# param name that contains it (for example "token" matches "login_token").
config :phoenix, :filter_parameters, ["password", "token", "peek-auth"]

# Hosts that can show the app in a frame (CSP frame-ancestors), next to 'self':
# the backoffices of Peek, ACME and CNG (ConnectNGo). The same list as
# PeekAppSDK.Plugs.PeekAuth.platform_frame_ancestors/0.
# Set FRAME_ANCESTORS (space-separated) to change the list at runtime.
# FRAME_ANCESTORS="*" lets each site show the app in a frame (no limit).
config :phoenix_starter_kit, :frame_ancestors, [
  # Peek
  "https://*.peek.com",
  "https://*.peeklabs.com",
  # ACME: prod (acmeticketing.com), sandboxes (acmeticketing.net), local stacks (acmeticketing.dev)
  "https://*.acmeticketing.com",
  "https://*.acmeticketing.net",
  "https://*.acmeticketing.dev",
  # CNG: prod and its staging, demo, qa and training environments
  "https://*.connectngo.com",
  "https://*.connectngo-staging.com",
  "https://*.connectngo-demo.com",
  "https://*.connectngo-qa.com",
  "https://*.connectngo-training.com"
]

# Configure timezone database
config :elixir, :time_zone_database, Tzdata.TimeZoneDatabase

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
