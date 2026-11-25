defmodule UsersCalendar.Vault do
  @moduledoc """
  Cloak vault used by `AshCloak` to encrypt OAuth tokens and optional secrets at rest.
  """
  use Cloak.Vault, otp_app: :users_calendar

  @impl GenServer
  def init(config) do
    key =
      case System.get_env("CLOAK_KEY") do
        nil ->
          Keyword.fetch!(config, :default_key)

        encoded_key ->
          Base.decode64!(encoded_key)
      end

    config =
      Keyword.put(config, :ciphers,
        default: {
          Cloak.Ciphers.AES.GCM,
          tag: "AES.GCM.V1", key: key, iv_length: 12
        }
      )

    {:ok, config}
  end
end
