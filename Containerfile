# Recipe for your website image.

# Start from a ready-made web server (nginx). The version is pinned,
# so your site doesn't break when a new nginx comes out.
FROM docker.io/library/nginx:1.30-alpine

# Copy your website into the folder nginx shows to visitors.
COPY site/ /usr/share/nginx/html/
