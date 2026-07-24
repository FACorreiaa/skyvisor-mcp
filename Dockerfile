# syntax=docker/dockerfile:1.7

FROM golang:1.26.5-alpine AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
RUN apk add --no-cache ca-certificates git
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build \
    -trimpath -ldflags="-s -w" -o /out/skyvisor-mcp ./cmd/skyvisor-mcp

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build /out/skyvisor-mcp /usr/local/bin/skyvisor-mcp
USER nonroot:nonroot
EXPOSE 8087
ENTRYPOINT ["/usr/local/bin/skyvisor-mcp"]
