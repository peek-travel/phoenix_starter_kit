import Config

# config/runtime.exs is executed for all environments, including
# during releases. It is executed after compilation and before the
# system starts, so it is typically used to load production configuration
# and secrets from environment variables or elsewhere. Do not define
# any compile-time configuration in here, as it won't be applied.
# The block below contains prod specific runtime configuration.

# ## Using releases
#
# If you use `mix release`, you need to explicitly enable the server
# by passing the PHX_SERVER=true when you start it:
#
#     PHX_SERVER=true bin/phoenix_starter_kit start
#
# Alternatively, you can use `mix phx.gen.release` to generate a `bin/server`
# script that automatically sets the env var above.
if System.get_env("PHX_SERVER") do
  config :phoenix_starter_kit, PhoenixStarterKitWeb.Endpoint, server: true
end

if config_env() == :dev do
  import Dotenvy
  source!(".env")

  # Configure Peek App SDK for development
  config :peek_app_sdk,
    peek_api_key: env!("PEEK_API_KEY", :string, nil),
    peek_app_secret: env!("PEEK_APP_SECRET", :string, nil),
    peek_app_id: env!("PEEK_APP_ID", :string, nil)

  # uncomment if you need a client secret token
  # client_secret_token: env!("CLIENT_SECRET_TOKEN", :string, nil)

  # These are important for local dev as if you need to use cloudflare (almost
  # certainly will) then you have to jump through some hoops to ensure it works.
  # See .env.example
  config :phoenix_starter_kit, PhoenixStarterKitWeb.Endpoint,
    url: [
      host: env!("PHX_HOST", :string, "localhost"),
      port: env!("PHX_PORT", :integer, 4000),
      scheme: env!("PHX_SCHEME", :string, "http")
    ]

  # Configure embedded app URL; this is used for redirecting to app store if
  # needed (oauth or from a landing page; can be helpful when testing)
  config :phoenix_starter_kit, embedded_app_url: env!("EMBEDDED_APP_URL", :string, nil)
end

if config_env() == :test do
  import Dotenvy
  source!(".env.test")
end

if config_env() == :prod do
  database_url =
    System.get_env("DATABASE_URL") ||
      raise """
      environment variable DATABASE_URL is missing.
      For example: ecto://USER:PASS@HOST/DATABASE
      """

  maybe_ipv6 = if System.get_env("ECTO_IPV6") in ~w(true 1), do: [:inet6], else: []

  config :phoenix_starter_kit, PhoenixStarterKit.Repo,
    # ssl: true,
    url: database_url,
    pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
    # For machines with several cores, consider starting multiple pools of `pool_size`
    # pool_count: 4,
    socket_options: maybe_ipv6

  # The secret key base is used to sign/encrypt cookies and other secrets.
  # A default value is used in config/dev.exs and config/test.exs but you
  # want to use a different value for prod and you most likely don't want
  # to check this value into version control, so we use an environment
  # variable instead.
  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise """
      environment variable SECRET_KEY_BASE is missing.
      You can generate one by calling: mix phx.gen.secret
      """

  host = System.get_env("PHX_HOST") || "example.com"
  port = String.to_integer(System.get_env("PORT") || "4000")

  config :phoenix_starter_kit, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")

  if System.get_env("SENTRY_DSN") do
    config :sentry,
      dsn: System.fetch_env!("SENTRY_DSN"),
      environment_name: System.get_env("SENTRY_ENVIRONMENT", "production"),
      enable_source_code_context: true,
      root_source_code_paths: [File.cwd!()]
  end

  config :phoenix_starter_kit, PhoenixStarterKitWeb.Endpoint,
    url: [host: host, port: 443, scheme: "https"],
    http: [
      # Enable IPv6 and bind on all interfaces.
      # Set it to  {0, 0, 0, 0, 0, 0, 0, 1} for local network only access.
      # See the documentation on https://hexdocs.pm/bandit/Bandit.html#t:options/0
      # for details about using IPv6 vs IPv4 and loopback vs public addresses.
      ip: {0, 0, 0, 0, 0, 0, 0, 0},
      port: port
    ],
    check_origin: ["//*.peeklabs.com", "//*.peek.com"],
    secret_key_base: secret_key_base

  # ## SSL Support
  #
  # To get SSL working, you will need to add the `https` key
  # to your endpoint configuration:
  #
  #     config :phoenix_starter_kit, PhoenixStarterKitWeb.Endpoint,
  #       https: [
  #         ...,
  #         port: 443,
  #         cipher_suite: :strong,
  #         keyfile: System.get_env("SOME_APP_SSL_KEY_PATH"),
  #         certfile: System.get_env("SOME_APP_SSL_CERT_PATH")
  #       ]
  #
  # The `cipher_suite` is set to `:strong` to support only the
  # latest and more secure SSL ciphers. This means old browsers
  # and clients may not be supported. You can set it to
  # `:compatible` for wider support.
  #
  # `:keyfile` and `:certfile` expect an absolute path to the key
  # and cert in disk or a relative path inside priv, for example
  # "priv/ssl/server.key". For all supported SSL configuration
  # options, see https://hexdocs.pm/plug/Plug.SSL.html#configure/1
  #
  # We also recommend setting `force_ssl` in your config/prod.exs,
  # ensuring no data is ever sent via http, always redirecting to https:
  #
  #     config :phoenix_starter_kit, PhoenixStarterKitWeb.Endpoint,
  #       force_ssl: [hsts: true]
  #
  # Check `Plug.SSL` for all available options in `force_ssl`.

  # ## Configuring the mailer
  #
  # In production you need to configure the mailer to use a different adapter.
  # Also, you may need to configure the Swoosh API client of your choice if you
  # are not using SMTP. Here is an example of the configuration:
  #
  #     config :phoenix_starter_kit, PhoenixStarterKit.Mailer,
  #       adapter: Swoosh.Adapters.Mailgun,
  #       api_key: System.get_env("MAILGUN_API_KEY"),
  #       domain: System.get_env("MAILGUN_DOMAIN")
  #
  # For this example you need include a HTTP client required by Swoosh API client.
  # Swoosh supports Hackney and Finch out of the box:
  #
  #     config :swoosh, :api_client, Swoosh.ApiClient.Hackney
  #
  # See https://hexdocs.pm/swoosh/Swoosh.html#module-installation for details.

  # Configure Peek App SDK for production
  config :peek_app_sdk,
    peek_api_key: System.fetch_env!("PEEK_API_KEY"),
    peek_app_secret: System.fetch_env!("PEEK_APP_SECRET"),
    peek_app_id: System.fetch_env!("PEEK_APP_ID"),
    posthog_key: System.fetch_env!("POSTHOG_KEY")

  # uncomment if you need a client secret token
  # client_secret_token: System.fetch_env!("CLIENT_SECRET_TOKEN")

  # ## Restricting paths to known addresses
  #
  # Server-to-server endpoints can be limited to the addresses of their callers.
  # No rules means every path is reachable from everywhere. Behind a proxy, name
  # the header the proxy sets with the client address ("fly-client-ip" on Fly.io).
  # The endpoint already has the plug. See PeekAppSDK.Plugs.IPAllowlist for the
  # details.
  #
  #     config :peek_app_sdk, PeekAppSDK.Plugs.IPAllowlist,
  #       client_ip_header: "fly-client-ip",
  #       rules: [
  #         {"/registry/api/*", ["192.0.2.10", "192.0.2.11"]},
  #         {["/peek-pro/api/on-booking-change"], ["192.0.2.10"]}
  #       ]

  # Configure embedded app URL. This isn't required so we aren't forcing you to
  # set this env var. For some apps it might be though (oauth redirects).
  config :phoenix_starter_kit, embedded_app_url: System.get_env("EMBEDDED_APP_URL")
end
