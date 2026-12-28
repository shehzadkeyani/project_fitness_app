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
 && for name in server migrate purge; do dart compile exe server/bin/$name.dart -o /out/bin/$name; done

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /out/bin /app/bin
COPY server/migrations /app/migrations
USER 65532
EXPOSE 8080
CMD ["/app/bin/server"]
