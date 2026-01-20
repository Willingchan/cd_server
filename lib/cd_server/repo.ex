defmodule CdServer.Repo do
  use Ecto.Repo,
    otp_app: :cd_server,
    adapter: Ecto.Adapters.Postgres
end
