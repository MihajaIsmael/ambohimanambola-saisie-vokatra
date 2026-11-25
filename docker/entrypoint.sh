#!/bin/sh
# Génère le fichier htpasswd de l'authentification HTTP Basic à partir
# des variables d'environnement, puis lance Apache.
set -eu

if [ -z "${APP_AUTH_USER:-}" ] || [ -z "${APP_AUTH_PASSWORD:-}" ]; then
    echo "ERREUR : APP_AUTH_USER et APP_AUTH_PASSWORD doivent être définis dans .env" >&2
    exit 1
fi

HTPASSWD_FILE=/etc/apache2/.htpasswd

# -i : mot de passe lu sur stdin (n'apparaît pas dans la liste des processus)
# -B : hachage bcrypt
printf '%s' "$APP_AUTH_PASSWORD" | htpasswd -iBc "$HTPASSWD_FILE" "$APP_AUTH_USER" >/dev/null 2>&1
chown root:www-data "$HTPASSWD_FILE"
chmod 640 "$HTPASSWD_FILE"

exec docker-php-entrypoint "$@"
