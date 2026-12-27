#!/bin/sh
# Tries Crux's published build on this computer: the website's install steps, a few commands, the browser page and the
# Claude Code plugin's launcher. Every step runs even when one fails; each one's output is kept in out/.
BUILD=$1
HERE=$(pwd)
OUT=$HERE/out
SITE=https://github.com/ZEUSXXIV/crux-downloads
mkdir -p "$OUT"
FAILED=0
SUMMARY=${GITHUB_STEP_SUMMARY:-$OUT/summary.md}
printf '| Step | Result | Seconds |\n|---|---|---|\n' >> "$SUMMARY"

# step <name> <allowed exit codes> <command...>: at most 90 seconds.
step() {
    name=$1; allowed=$2; shift 2
    start=$(date +%s)
    perl -e 'alarm 90; exec @ARGV or exit 127' "$@" > "$OUT/$name.txt" 2>&1 < /dev/null
    code=$?
    took=$(($(date +%s) - start))
    result=FAILED
    for a in $allowed; do [ "$code" = "$a" ] && result=ok; done
    [ "$result" = ok ] || FAILED=1
    echo "=== $name: $result (exit $code, ${took}s)"
    head -n 30 "$OUT/$name.txt" | cut -c1-300
    printf '| %s | %s (exit %s) | %s |\n' "$name" "$result" "$code" "$took" >> "$SUMMARY"
}

echo "$(uname -a)"; command -v sw_vers >/dev/null && sw_vers

# 1. The website's steps, word for word but for the build's name, in a home folder of its own.
HOME_REAL=$HOME
export HOME=$HERE/home; mkdir -p "$HOME"
mkdir -p "$HERE/dl"
cat > "$HERE/dl/steps.sh" <<STEPS
set -ex
cd "$HERE/dl"
curl -sSLO $SITE/releases/latest/download/crux-$BUILD.tar.gz
curl -sSLO $SITE/releases/latest/download/crux-$BUILD.tar.gz.sha256
sha256sum -c crux-$BUILD.tar.gz.sha256
mkdir -p ~/.local/share/crux && tar -xzf crux-$BUILD.tar.gz -C ~/.local/share/crux
chmod +x ~/.local/share/crux/Crux && ln -sf ~/.local/share/crux/Crux ~/.local/bin/crux
STEPS
step 01-website-steps 0 sh "$HERE/dl/steps.sh"

CRUX=$HOME/.local/share/crux/Crux
[ -f "$CRUX" ] || { mkdir -p "$HOME/.local/share/crux"; tar -xzf "$HERE/dl/crux-$BUILD.tar.gz" -C "$HOME/.local/share/crux"; chmod +x "$CRUX"; }
file "$CRUX"
step 02-starts-unsigned 0 "$CRUX" --version
if [ "$(uname -s)" = Darwin ]; then
    step 03-codesign 0 codesign --force -s - "$CRUX"
    step 04-starts-signed 0 "$CRUX" --version
fi

# 2. The command line on this repository's migrations.
R="--repo $HERE --migrations db/migrations --no-github"
step 10-stats 0 "$CRUX" stats $R
step 11-list 0 "$CRUX" list $R
step 12-timeline 0 "$CRUX" timeline Orders.Discount $R
step 13-why-no-ai 0 "$CRUX" why Customers --no-ai $R
step 14-check-rename "0 2" "$CRUX" check $R --head origin/rename-email --base origin/main --out "$OUT/check-rename.md"
step 15-check-type "0 2" "$CRUX" check $R --head origin/discount-to-int --base origin/main --out "$OUT/check-type.md"
step 16-report 0 "$CRUX" report /explain Orders $R

# 3. PostgreSQL migrations, for which only Windows has PostgreSQL's own parser.
PG=$HERE/pg; mkdir -p "$PG/migrations"
cat > "$PG/migrations/V1__shop.sql" <<'SQL'
CREATE TABLE customers (id BIGSERIAL PRIMARY KEY, email TEXT NOT NULL, tags JSONB DEFAULT '{}'::jsonb);
CREATE TABLE orders (id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, customer_id BIGINT REFERENCES customers(id), total NUMERIC(12,2));
SQL
cat > "$PG/migrations/V2__status.sql" <<'SQL'
ALTER TABLE orders ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'new';
CREATE OR REPLACE FUNCTION open_orders() RETURNS bigint LANGUAGE sql AS $$ SELECT count(*) FROM orders WHERE status = 'new' $$;
SQL
(cd "$PG" && git init -q && git add . && git -c user.name=trial -c user.email=trial@example.com commit -qm "Shop")
step 20-postgres-stats 0 "$CRUX" stats --repo "$PG" --migrations migrations --no-github
step 21-postgres-list 0 sh -c "'$CRUX' list --repo '$PG' --migrations migrations --no-github | grep -i orders"
# A branch that breaks a function: on Windows the check stops it. What does it say here?
(cd "$PG" && git branch -M main && git switch -qc drop-status && echo 'ALTER TABLE orders DROP COLUMN status;' > migrations/V3__drop.sql &&
    git add . && git -c user.name=trial -c user.email=trial@example.com commit -qm "Drop status")
step 22-postgres-check 2 "$CRUX" check --repo "$PG" --migrations migrations --no-github --base main --head drop-status

# 4. The page in a browser.
"$CRUX" serve $R --port 5177 > "$OUT/30-serve-log.txt" 2>&1 < /dev/null &
SERVE=$!
i=0; until curl -s -o /dev/null http://127.0.0.1:5177/ || [ $i -ge 30 ]; do i=$((i + 1)); sleep 1; done
step 30-serve-page 0 sh -c 'curl -sS -f -o page.html -w "%{http_code} %{size_download} bytes\n" http://127.0.0.1:5177/ && grep -o "<title>[^<]*" page.html'
step 31-serve-api 0 curl -sS -f http://127.0.0.1:5177/api/app
kill $SERVE 2>/dev/null; wait $SERVE 2>/dev/null
echo "=== serve log"; head -n 30 "$OUT/30-serve-log.txt"

# 5. The plugin's launcher, downloading Crux by itself, asked for its tools as Claude Code would.
curl -sSL -o "$HERE/dl/launcher" https://raw.githubusercontent.com/ZEUSXXIV/crux-downloads/HEAD/claude-plugin/bin/crux
cat > "$HERE/dl/mcp.sh" <<MCP
{ echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"trial","version":"1"}}}'
  echo '{"jsonrpc":"2.0","method":"notifications/initialized"}'
  echo '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
  echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"describe_table","arguments":{"table":"Orders"}}}'
  i=0; until grep -q '"id":3' "$OUT/mcp-answers.txt" 2>/dev/null || [ \$i -ge 70 ]; do i=\$((i + 1)); sleep 1; done; } | CLAUDE_PLUGIN_DATA="$HERE/plugin-data" sh "$HERE/dl/launcher" mcp $R > "$OUT/mcp-answers.txt"
cut -c1-700 "$OUT/mcp-answers.txt"
grep -q '"id":2' "$OUT/mcp-answers.txt" && grep -q '"id":3' "$OUT/mcp-answers.txt"
MCP
step 40-plugin-mcp 0 sh "$HERE/dl/mcp.sh"

export HOME=$HOME_REAL
cat "$SUMMARY" 2>/dev/null | tail -n 25
exit $FAILED
