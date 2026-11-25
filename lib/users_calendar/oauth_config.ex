defmodule UsersCalendar.OAuthConfig do
  @moduledoc """
  Resolves shared OAuth application credentials for Zoho CRM and Microsoft Entra ID,
  falling back from optional per-instance overrides to global runtime configuration.
  """

  alias UsersCalendar.Integrations.SyncInstance

  @default_zoho_scopes [
    "ZohoCRM.users.READ",
    "ZohoCRM.modules.events.ALL",
    "ZohoCRM.org.READ"
  ]

  @spec zoho_credentials(SyncInstance.t() | nil) :: {:ok, map()} | {:error, term()}
  def zoho_credentials(instance \\ nil) do
    cfg = Application.get_env(:users_calendar, :zoho_oauth, [])

    client_id =
      non_blank(instance && instance.zoho_client_id) ||
        non_blank(Keyword.get(cfg, :client_id))

    client_secret =
      non_blank(instance && instance.zoho_client_secret) ||
        non_blank(Keyword.get(cfg, :client_secret))

    redirect_uri =
      non_blank(Keyword.get(cfg, :redirect_uri)) ||
        default_redirect_uri("/auth/zoho/callback")

    accounts_server =
      non_blank(Keyword.get(cfg, :default_accounts_server)) ||
        "https://accounts.zoho.com"

    scopes = Keyword.get(cfg, :scopes, @default_zoho_scopes)

    if client_id && client_secret do
      {:ok,
       %{
         client_id: client_id,
         client_secret: client_secret,
         redirect_uri: redirect_uri,
         default_accounts_server: accounts_server,
         scopes: scopes
       }}
    else
      {:error, :missing_zoho_oauth_credentials}
    end
  end

  @spec microsoft_credentials(SyncInstance.t() | nil) :: {:ok, map()} | {:error, term()}
  def microsoft_credentials(instance \\ nil) do
    cfg = Application.get_env(:users_calendar, :microsoft_oauth, [])

    client_id =
      non_blank(instance && instance.microsoft_client_id) ||
        non_blank(Keyword.get(cfg, :client_id))

    client_secret =
      non_blank(instance && instance.microsoft_client_secret) ||
        non_blank(Keyword.get(cfg, :client_secret))

    redirect_uri =
      non_blank(Keyword.get(cfg, :redirect_uri)) ||
        default_redirect_uri("/auth/microsoft/callback")

    if client_id && client_secret do
      {:ok,
       %{
         client_id: client_id,
         client_secret: client_secret,
         redirect_uri: redirect_uri
       }}
    else
      {:error, :missing_microsoft_oauth_credentials}
    end
  end

  @spec configured_status() :: %{zoho?: boolean(), microsoft?: boolean()}
  def configured_status do
    %{
      zoho?: match?({:ok, _}, zoho_credentials()),
      microsoft?: match?({:ok, _}, microsoft_credentials())
    }
  end

  defp default_redirect_uri(path) do
    UsersCalendarWeb.Endpoint.url() <> path
  end

  defp non_blank(value) when is_binary(value) do
    case String.trim(value) do
      "" -> nil
      trimmed -> trimmed
    end
  end

  defp non_blank(_), do: nil
end
