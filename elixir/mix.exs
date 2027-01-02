defmodule SvmmProto.MixProject do
  use Mix.Project

  def project do
    [
      app: :svmm_proto,
      version: "0.14.0",
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application, do: [extra_applications: [:logger]]

  defp deps do
    [
      {:protobuf, "~> 0.17"},
      {:grpc, "~> 1.1"},
      {:gun, "~> 2.7"}
    ]
  end
end
