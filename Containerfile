# ---------------------------------------------------------------
# Containerfile for the STATIC website (HTML + CSS only).
# A Containerfile is a recipe: podman reads it from top to bottom
# and builds an "image" (a packed-up copy of your website + server).
# ---------------------------------------------------------------

# 1. Start from a small, ready-made web server image.
#    - "docker.io/..." is the full name, so podman never has to guess.
#    - "1.30-alpine" is a PINNED version: your site will not suddenly
#      break because someone released a new version.
#    - "nginx-unprivileged" runs as a normal user, not as root (safer),
#      and listens on port 8080 inside the container.
FROM docker.io/nginxinc/nginx-unprivileged:1.30-alpine

# 2. Our own small web server settings (hides the version number,
#    adds a /health page, sets a few safety headers).
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# 3. Copy your website files into the folder nginx serves.
COPY site/ /usr/share/nginx/html/

# 4. Never run as root. (The base image already uses user 101 "nginx",
#    we just say it again so it is obvious.)
USER 101

# 5. Tell everybody which port the app listens on INSIDE the container.
EXPOSE 8080

# 6. Health check: every 30 seconds podman asks "are you OK?".
#    If /health does not answer, "podman ps" shows "unhealthy".
#    (Needs "podman build --format docker", see the README.)
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1
