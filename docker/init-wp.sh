#!/bin/sh
# Entrypoint for the "wp-cli" service ("site" profile in docker-compose.yml).
#
# Without arguments it installs WordPress once and activates WPFAevent.
# With arguments it runs them instead, e.g.:
#   docker compose --profile site run --rm wp-cli wp plugin list
set -eu

# The MariaDB client tools in the wordpress:cli image (11.4+) verify the server certificate
# and reject the one the local MySQL container generates, so `wp db` commands fail. WP-CLI
# passes --no-defaults, which rules out an option file, so put wrappers first in PATH that
# add the flag (after the option-file flag, which must stay the first argument).
client_dir=/tmp/wpfaevent-db-client
mkdir -p "$client_dir"
for tool in mariadb mariadb-dump mariadb-check; do
	cat > "$client_dir/$tool" <<EOF
#!/bin/sh
case "\${1:-}" in
	--no-defaults | --defaults-file=* | --defaults-extra-file=* | --print-defaults)
		first="\$1"
		shift
		exec /usr/bin/$tool "\$first" --skip-ssl-verify-server-cert "\$@"
		;;
esac
exec /usr/bin/$tool --skip-ssl-verify-server-cert "\$@"
EOF
	chmod +x "$client_dir/$tool"
done
PATH="$client_dir:$PATH"
export PATH

if [ "$#" -gt 0 ]; then
	exec "$@"
fi

: "${WP_URL:?WP_URL is not set}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is not set}"
: "${WP_ADMIN_PASSWORD:?WP_ADMIN_PASSWORD is not set}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL is not set}"

MAX_RETRIES=30

echo "Waiting for the WordPress container to create wp-config.php..."
retries=0
until [ -f wp-config.php ]; do
	retries=$((retries + 1))
	if [ "$retries" -ge "$MAX_RETRIES" ]; then
		echo "Error: wp-config.php was not created; check: docker compose --profile site logs wordpress" >&2
		exit 1
	fi
	sleep 2
done

echo "Waiting for the database..."
retries=0
until wp db query "SELECT 1" >/dev/null 2>&1; do
	retries=$((retries + 1))
	if [ "$retries" -ge "$MAX_RETRIES" ]; then
		echo "Error: could not connect to the database. Last error:" >&2
		wp db query "SELECT 1" || true
		exit 1
	fi
	sleep 2
done

if wp core is-installed 2>/dev/null; then
	echo "WordPress is already installed."
else
	echo "Installing WordPress..."
	wp core install \
		--url="$WP_URL" \
		--title="${WP_TITLE:-WPFAevent Dev}" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$WP_ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL" \
		--skip-email
	wp rewrite structure '/%postname%/'
fi

wp plugin activate wpfaevent

echo "=================================================="
echo " WordPress is ready: $WP_URL"
echo " Admin: $WP_URL/wp-admin (user: $WP_ADMIN_USER)"
echo "=================================================="
