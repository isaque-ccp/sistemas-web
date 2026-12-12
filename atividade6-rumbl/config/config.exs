import Config

config :rumbl,
  ecto_repos: [Rumbl.Repo],
  generators: [timestamp_type: :utc_datetime]

config :rumbl, RumblWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: RumblWeb.ErrorHTML, json: RumblWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Rumbl.PubSub,
  live_view: [signing_salt: "RuJfEIVe"]

config :phoenix_live_view,
  root_tag_attribute: "phx-r"

config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason
config :phoenix, :filter_parameters, ["password", "password_hash"]

import_config "#{config_env()}.exs"
