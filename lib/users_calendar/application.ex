defmodule UsersCalendar.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      UsersCalendarWeb.Telemetry,
      UsersCalendar.Vault,
      UsersCalendar.Repo,
      {Oban, Application.fetch_env!(:users_calendar, Oban)},
      {DNSCluster, query: Application.get_env(:users_calendar, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: UsersCalendar.PubSub},
      # Start a worker by calling: UsersCalendar.Worker.start_link(arg)
      # {UsersCalendar.Worker, arg},
      # Start to serve requests, typically the last entry
      UsersCalendarWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: UsersCalendar.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    UsersCalendarWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
