# Contributing

1. Read [docs/adding-a-message.md](docs/adding-a-message.md).
2. Change `.proto` files and helpers, run `make generate`, commit the generated code.
3. `make check`, `go test ./...` and `cd elixir && mix test` must pass.
4. Breaking changes need a new event type version (`...v2`), never an edit of `v1`.
