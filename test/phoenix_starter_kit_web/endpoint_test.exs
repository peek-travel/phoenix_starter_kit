defmodule PhoenixStarterKitWeb.EndpointTest do
  # Not async: the tests change the application environment.
  use PhoenixStarterKitWeb.ConnCase, async: false

  import ExUnit.CaptureLog

  alias PeekAppSDK.Plugs.IPAllowlist

  describe "address restrictions" do
    setup do
      on_exit(fn -> Application.delete_env(:peek_app_sdk, IPAllowlist) end)
    end

    test "refuse a restricted route before it reaches the router", %{conn: conn} do
      Application.put_env(:peek_app_sdk, IPAllowlist, rules: [{"/health", ["9.9.9.9"]}])

      {conn, _log} = with_log(fn -> post(conn, ~p"/health", %{"checkType" => "health"}) end)

      assert json_response(conn, 403) == %{"error" => "Forbidden"}
    end

    test "serve the route to an allowed address", %{conn: conn} do
      Application.put_env(:peek_app_sdk, IPAllowlist, rules: [{"/health", ["127.0.0.1"]}])

      conn = post(conn, ~p"/health", %{"checkType" => "health"})

      assert %{"ragStatus" => "green"} = json_response(conn, 200)
    end
  end
end
