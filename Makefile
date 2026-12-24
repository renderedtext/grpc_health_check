.PHONY: test pb.gen

ELIXIR_IMAGE?=elixir:1.20.5-otp-28

test:
	docker run --rm -v $(PWD):/app -w /app -e MIX_ENV=test $(ELIXIR_IMAGE) sh -c "mix local.hex --force && mix local.rebar --force && mix deps.get && mix test"

pb.gen:
	rm -rf lib/protos && mkdir -p lib/protos
	protoc -I lib/protodef --elixir_out=plugins=grpc:lib/protos --plugin=`echo ~/.mix/escripts/protoc-gen-elixir` lib/protodef/health.proto
