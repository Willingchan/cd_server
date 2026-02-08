defmodule CdServer.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    # 从配置文件中读取 mongo 配置
    mongo_config = Application.get_env(:cd_server, :mongodb)

    children = [
      CdServerWeb.Telemetry,
      CdServer.Repo,
      {DNSCluster, query: Application.get_env(:cd_server, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: CdServer.PubSub},
      # Start a worker by calling: CdServer.Worker.start_link(arg)
      # {CdServer.Worker, arg},
      # Start to serve requests, typically the last entry# 启动 MongoDB 进程
      {Mongo, [name: :mongo] ++ mongo_config},
      {Finch, name: CdServer.Finch},
      CdServerWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: CdServer.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    CdServerWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
