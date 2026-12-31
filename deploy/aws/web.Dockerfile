# Builds the browser version for a server where sign-in has the same address.
# From the repository root:
#   docker build -f deploy/aws/web.Dockerfile --output /opt/fit-persona/web .
FROM debian:stable-slim AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils
# The same version as in .github/workflows/app.yml.
ARG FLUTTER_VERSION=3.50.4
RUN git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter /flutter \
 && /flutter/bin/flutter precache --web --no-android --no-ios
ENV PATH=/flutter/bin:$PATH
WORKDIR /src
COPY pubspec.yaml pubspec.lock ./
COPY packages packages
COPY server server
COPY app app
RUN flutter pub get --enforce-lockfile \
 && cd app \
 && flutter build web --base-href /app/ --no-web-resources-cdn --dart-define=AUTH_URL=/auth/v1

FROM scratch
COPY --from=build /src/app/build/web /
