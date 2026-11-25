# Regenerate Go and Elixir code from the .proto files.
# Requires: protoc, protoc-gen-go, protoc-gen-go-grpc, protoc-gen-elixir (see README).

PROTO_DIRS := proto third_party/cloudevents
PROTOS := $(shell cd proto && find . -name '*.proto' | sed 's|^\./||') $(shell cd third_party/cloudevents && find . -name '*.proto' | sed 's|^\./||')
CE_GO_PKG := github.com/propedeutica/svmm-proto/gen/go/io/cloudevents/v1;cloudeventsv1

.PHONY: generate clean check

generate: clean
	mkdir -p gen/go elixir/lib/generated
	protoc $(addprefix -I,$(PROTO_DIRS)) \
	  --go_out=gen/go --go_opt=paths=source_relative \
	  --go_opt=Mio/cloudevents/v1/cloudevents.proto='$(CE_GO_PKG)' \
	  --go-grpc_out=gen/go --go-grpc_opt=paths=source_relative \
	  --go-grpc_opt=Mio/cloudevents/v1/cloudevents.proto='$(CE_GO_PKG)' \
	  $(PROTOS)
	protoc $(addprefix -I,$(PROTO_DIRS)) \
	  --elixir_out=plugins=grpc:elixir/lib/generated \
	  $(PROTOS)

clean:
	rm -rf gen/go/* elixir/lib/generated/*

# CI: fail if committed generated code is stale.
check: generate
	git diff --exit-code -- gen elixir/lib/generated
