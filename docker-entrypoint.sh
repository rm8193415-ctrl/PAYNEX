#!/bin/sh
# Recreate pp-config.php from environment variables on every start,
# so the config survives Render restarts/redeploys (free plan has no disk).
if [ -n "$DB_HOST" ]; then
php <<'PHP'
<?php
$q = function ($k) { return var_export((string) getenv($k), true); };
$cfg = "<?php\n"
  . "    \$db_host = " . $q('DB_HOST') . ";\n"
  . "    \$db_port = " . $q('DB_PORT') . ";\n"
  . "    \$db_user = " . $q('DB_USER') . ";\n"
  . "    \$db_pass = " . $q('DB_PASS') . ";\n"
  . "    \$db_name = " . $q('DB_NAME') . ";\n"
  . "    \$db_prefix = " . $q('DB_PREFIX') . ";\n"
  . "?>\n";
file_put_contents('/var/www/html/pp-config.php', $cfg);
PHP
chown www-data:www-data /var/www/html/pp-config.php
fi
exec apache2-foreground
