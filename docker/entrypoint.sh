#!/usr/bin/env bash
# Entrypoint for the "tools" and "test" services in docker-compose.yml.
#
# Before running the given command it installs dependencies from the checked-in
# lockfiles when they are missing or outdated and, for PHPUnit runs, prepares the
# WordPress test library and the isolated test database with `composer setup-tests`.
set -euo pipefail

mkdir -p "$HOME"
# The checkout may belong to another user than the container's (e.g. on macOS).
git config --global --add safe.directory /app

# Must match the database name used by the "setup-tests" script in composer.json.
TEST_DB=wordpress_test
WP_VERSION="${WP_VERSION:-latest}"
WP_TESTS_DIR=/tmp/wordpress-tests-lib
VERSION_STAMP="$WP_TESTS_DIR/.wpfaevent-wp-version"
TARGET_FILE=/tmp/.wpfaevent-wp-target

ensure_composer_deps() {
	if [ ! -f vendor/autoload.php ] || [ composer.lock -nt vendor/composer/installed.json ]; then
		echo "Installing PHP dependencies from composer.lock..."
		# Composer caps each download at max(default_socket_timeout, 300) seconds;
		# raise it so large packages (PHPStan is ~29 MB) finish on slow connections.
		php -d default_socket_timeout=3600 "$(command -v composer)" install --no-interaction --no-progress --prefer-dist
		touch vendor/composer/installed.json
	fi
}

ensure_npm_deps() {
	if [ ! -f node_modules/.package-lock.json ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
		echo "Installing JavaScript dependencies from package-lock.json..."
		npm ci --no-audit --no-fund
	fi
}

mysql_test() {
	MYSQL_PWD="$WP_DB_PASS" mariadb --host="$WP_DB_HOST" --user="$WP_DB_USER" "$@"
}

ensure_wp_test_env() {
	: "${WP_DB_HOST:?WP_DB_HOST is not set; run PHPUnit with: docker compose run --rm test}"
	: "${WP_DB_USER:?WP_DB_USER is not set}"
	: "${WP_DB_PASS:?WP_DB_PASS is not set}"

	# Serialize setup when several test containers start at the same time.
	local lock_dir=/tmp/.wp-test-setup.lock retries=0
	while ! mkdir "$lock_dir" 2>/dev/null; do
		retries=$((retries + 1))
		if [ "$retries" -ge 60 ]; then
			echo "Error: another container has held $lock_dir for 2 minutes." >&2
			echo "If no other test run is active, remove the stale lock with:" >&2
			echo "  docker compose run --rm --entrypoint rmdir test $lock_dir" >&2
			exit 1
		fi
		sleep 2
	done
	trap 'rmdir "'"$lock_dir"'" 2>/dev/null || true' EXIT

	if [ "$(cat "$VERSION_STAMP" 2>/dev/null)" != "$WP_VERSION" ] || ! mysql_test -e "USE \`$TEST_DB\`" 2>/dev/null; then
		echo "Preparing the WordPress $WP_VERSION test library and the $TEST_DB database..."
		echo "The first run downloads WordPress and its test suite, which can take a few minutes."
		# The installer keeps files that are already there, so remove them when the
		# version changes; after a failed attempt they are kept and the retry resumes.
		if [ "$(cat "$TARGET_FILE" 2>/dev/null)" != "$WP_VERSION" ]; then
			rm -rf /tmp/wordpress /tmp/wordpress.tar.gz /tmp/wp-latest.json "$WP_TESTS_DIR"
			echo "$WP_VERSION" > "$TARGET_FILE"
		elif ! gzip -t /tmp/wordpress.tar.gz 2>/dev/null; then
			# An interrupted download may have left a partly extracted WordPress.
			rm -rf /tmp/wordpress /tmp/wordpress.tar.gz
		fi
		# The installer asks interactively before replacing an existing database.
		mysql_test -e "DROP DATABASE IF EXISTS \`$TEST_DB\`"
		if ! composer setup-tests; then
			echo "Error: preparing the WordPress test environment failed (see above)." >&2
			echo "Download errors are usually temporary: run the same command again;" >&2
			echo "completed downloads are kept." >&2
			exit 1
		fi
		echo "$WP_VERSION" > "$VERSION_STAMP"
	fi

	# Release the lock here: `exec` below replaces this shell, so the trap never fires.
	rmdir "$lock_dir"
	trap - EXIT
}

command_line="$*"
case "$command_line" in
	composer* | php* | vendor/* | "npm run check"*) ensure_composer_deps ;;
esac
case "${1:-}" in
	npm | npx) ensure_npm_deps ;;
esac
case "$command_line" in
	"composer test"* | "composer run test"* | *phpunit*) ensure_wp_test_env ;;
esac

exec "$@"
