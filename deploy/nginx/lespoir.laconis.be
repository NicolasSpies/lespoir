# lespoir.laconis.be — L'Espoir asbl · Astro SSR frontend
#
# Source of truth: deploy/nginx/lespoir.laconis.be in the repo.
# Safe-deploy: backup -> cp -> nginx -t -> systemctl reload nginx.
#
# Architecture:
#   nginx (80/443) -> Astro SSR Node process (127.0.0.1:4325, pm2 app "lespoir")
#   Hashed build assets (/assets/) served directly by nginx (immutable cache).
#   Short micro-cache in front of SSR HTML (snippets/astro-cache.conf) — CMS
#   changes visible within ~30s; session/preview requests bypass it.
#
# TLS: uses the shared acme.sh WILDCARD cert *.laconis.be (no per-domain certbot,
# consistent with the other laconis subdomains). An exact server_name matches
# BEFORE the *.laconis.be wildcard fallback block, so this vhost wins on :443.

# --- HTTP :80 — ACME + redirect to HTTPS ---
server {
    listen 80;
    listen [::]:80;
    server_name lespoir.laconis.be;
    include snippets/security-headers-embed.conf;

    location ^~ /.well-known/acme-challenge/ { root /var/www/certbot; default_type "text/plain"; }
    location / { return 301 https://$host$request_uri; }
}

# --- HTTPS :443 — SSR ---
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name lespoir.laconis.be;

    ssl_certificate     /etc/ssl/laconis-wildcard/fullchain.pem;
    ssl_certificate_key /etc/ssl/laconis-wildcard/key.pem;

    root /var/www/lespoir/client;

    include snippets/security-headers-embed.conf;
    add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://lespoir.contentcore.app; font-src 'self' data:; connect-src 'self' https://lespoir.contentcore.app; frame-src 'none'; object-src 'none'; base-uri 'self'; form-action 'self' https://lespoir.contentcore.app; frame-ancestors 'self'" always;

    # Hashed, content-addressed build assets — immutable
    location /assets/ {
        include snippets/security-headers-embed.conf;
        add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://lespoir.contentcore.app; font-src 'self' data:; connect-src 'self' https://lespoir.contentcore.app; frame-src 'none'; object-src 'none'; base-uri 'self'; form-action 'self' https://lespoir.contentcore.app; frame-ancestors 'self'" always;
        add_header Cache-Control "public, max-age=31536000, immutable" always;
        try_files $uri =404;
    }

    # Public static files shipped in client/ (favicon, fonts, images, css/js, robots, …)
    location ~* \.(ico|webmanifest|svg|jpg|jpeg|png|webp|avif|gif|woff2?|ttf|otf|css|js|txt|xml)$ {
        include snippets/security-headers-embed.conf;
        add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://lespoir.contentcore.app; font-src 'self' data:; connect-src 'self' https://lespoir.contentcore.app; frame-src 'none'; object-src 'none'; base-uri 'self'; form-action 'self' https://lespoir.contentcore.app; frame-ancestors 'self'" always;
        add_header Cache-Control "public, max-age=86400" always;
        try_files $uri @node;
    }

    location / { try_files $uri @node; }

    # SSR Node process + micro-cache
    location @node {
        include snippets/security-headers-embed.conf;
        add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://lespoir.contentcore.app; font-src 'self' data:; connect-src 'self' https://lespoir.contentcore.app; frame-src 'none'; object-src 'none'; base-uri 'self'; form-action 'self' https://lespoir.contentcore.app; frame-ancestors 'self'" always;
        include snippets/cc-html-cache.conf;   # CACHE-LIVE: Zone je Mandant, kein alter Stand bei Ablauf
        proxy_pass http://127.0.0.1:4325;
        proxy_http_version 1.1;
        proxy_set_header Host              $host;
        proxy_set_header X-Real-IP         $remote_addr;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
