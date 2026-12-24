defmodule GrpcHealthCheckTest do
  use ExUnit.Case

  import ExUnit.CaptureLog

  alias Grpc.Health.V1.{Health, HealthCheckRequest, HealthCheckResponse}

  # The port GrpcHealthCheck.Client connects to
  @port 50_051

  setup_all do
    {:ok, _} = Application.ensure_all_started(:gun)
    {:ok, _, @port} = GRPC.Server.start(GrpcHealthCheck.Server, @port)
    on_exit(fn -> GRPC.Server.stop(GrpcHealthCheck.Server) end)
  end

  test "the server answers that it is serving" do
    {:ok, channel} = GRPC.Stub.connect("localhost:#{@port}")

    assert {:ok, %HealthCheckResponse{} = reply} =
             Health.Stub.check(channel, HealthCheckRequest.new(service: "any"))

    serving = HealthCheckResponse.ServingStatus.value(:SERVING)
    assert HealthCheckResponse.encode(reply) == <<8, serving>>
  end

  test "mix healthcheck succeeds and logs only when verbose" do
    assert capture_log(fn -> Mix.Tasks.Healthcheck.run([]) end) == ""

    Application.put_env(:grpc_health_check, :verbose_log, true)
    on_exit(fn -> Application.put_env(:grpc_health_check, :verbose_log, false) end)

    assert capture_log(fn -> Mix.Tasks.Healthcheck.run([]) end) =~
             "Healthcheck request completed"
  end
end
