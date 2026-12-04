<?php
$d = __DIR__ . '/pp-content/pp-modules/pp-gateways/';
echo "folder: " . (is_dir($d) ? 'YES' : 'NO') . "<br>";
$g = glob($d . '*', GLOB_ONLYDIR);
echo "count: " . count($g) . "<br>";
foreach (array_slice($g, 0, 6) as $x) {
    echo basename($x) . " - " . (file_exists($x . '/class.php') ? 'class.php OK' : 'NO class.php') . "<br>";
}
