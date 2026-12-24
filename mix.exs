defmodule GrpcHealthCheck.Mixfile do
  use Mix.Project

  def project do
    [
      app: :grpc_health_check,
      version: "0.1.0",
      elixir: "~> 1.11",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      mod: {GrpcHealthCheck, []},
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:protobuf, "~> 0.5.4 or ~> 0.7.1"},
      {:grpc, "~> 0.5.0-beta.1"},
      # gRPC 0.5 asks for versions that don't compile on OTP 28
      {:cowboy, "~> 2.15.0", only: [:dev, :test], override: true},
      {:cowlib, "~> 2.16.1", only: [:dev, :test], override: true}
    ]
  end
end
