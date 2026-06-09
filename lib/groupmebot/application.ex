defmodule Groupmebot.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      GroupmebotWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:groupmebot, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Groupmebot.PubSub},
      Groupmebot.ChatBuffer,
      # Start the Finch HTTP client for sending emails
      {Finch, name: Groupmebot.Finch},
      # Start a worker by calling: Groupmebot.Worker.start_link(arg)
      # {Groupmebot.Worker, arg},
      # Start to serve requests, typically the last entry
      GroupmebotWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Groupmebot.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    GroupmebotWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
