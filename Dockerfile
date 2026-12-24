FROM golang:1.26 AS builder

RUN go version

COPY . /go/src/github.com/TicketsBot/data-removal-service
WORKDIR  /go/src/github.com/TicketsBot/data-removal-service

RUN set -eux && \
    go mod download && \
    go mod verify

RUN GOOS=linux GOARCH=amd64 \
    go build \
    -trimpath \
    -o service cmd/data-removal-service/main.go

# Prod container
FROM debian:trixie-slim

RUN apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -u 1000 container

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=builder /go/src/github.com/TicketsBot/data-removal-service/service /srv/data-removal-service/service

USER 1000
WORKDIR /srv/data-removal-service

CMD ["/srv/data-removal-service/service"]
