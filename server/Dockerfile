# Build from the repository root: docker build -f server/Dockerfile .
FROM dart:3.14 AS build
WORKDIR /src
# The app is part of the workspace but needs Flutter, so build without it.
COPY server/dev/workspace.yaml pubspec.yaml
COPY pubspec.lock pubspec.lock
COPY packages packages
COPY server server
RUN dart pub get --no-example \
 && mkdir -p /out/bin \
 && for name in server migrate purge import_foods; do dart compile exe server/bin/$name.dart -o /out/bin/$name; done

# ffmpeg makes uploaded videos small enough for phones.
FROM debian:stable-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && install -d -o 65532 -g 65532 /content
COPY --from=build /out/bin /app/bin
COPY server/migrations /app/migrations
COPY server/web /app/web
ENV CONTENT_DIR=/content
USER 65532
EXPOSE 8080
CMD ["/app/bin/server"]
