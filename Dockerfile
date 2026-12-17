FROM golang:alpine AS builder
WORKDIR /app

RUN apk add --no-cache upx ca-certificates

COPY go.mod main.go index.tmpl.html ./

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build -trimpath -ldflags="-s -w" -o /app/server . \
    && upx --best --lzma /app/server

FROM scratch
WORKDIR /app

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=builder /app/server ./server
COPY --from=builder /app/index.tmpl.html ./index.tmpl.html

USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["./server"]
