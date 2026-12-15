# Production image for paclema.com
#
# Stage 1 renders the site with Hugo into static files (public/).
# Stage 2 serves those files with nginx. The final image has no Hugo, no Go
# and no source code: only the generated HTML/CSS/JS.
#
# Build and run locally:
#   docker build -t paclema.com:local .
#   docker run --rm -p 8080:80 paclema.com:local

# Same Hugo image used by the development server. Pinned, so a new Hugo
# release can not break production without notice.
ARG HUGO_IMAGE=hugomods/hugo:exts-0.148.2

# The static files are the same for every CPU architecture, so Hugo runs on the
# build machine's native platform ($BUILDPLATFORM) even when building for arm64.
FROM --platform=$BUILDPLATFORM ${HUGO_IMAGE} AS build
WORKDIR /src
COPY . .
# .git is copied too: config.yaml has enableGitInfo, which reads the git
# history to get the "last updated" date of every page.
# The commit and the build date are passed to Hugo as site params, to show the
# version of the site in the footer and in /version.json.
# No --buildDrafts: pages with "draft: true" are not published.
RUN git config --global --add safe.directory /src \
 && HUGO_PARAMS_BUILDCOMMIT="$(git rev-parse HEAD)" \
    HUGO_PARAMS_BUILDDATE="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    hugo --minify --gc --environment production

FROM nginx:stable-alpine
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/public /usr/share/nginx/html
