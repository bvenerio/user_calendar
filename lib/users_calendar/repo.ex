defmodule UsersCalendar.Repo do
  use Ecto.Repo,
    otp_app: :users_calendar,
    adapter: Ecto.Adapters.Postgres
end
