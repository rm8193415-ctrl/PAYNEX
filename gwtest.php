<?php
ini_set('display_errors', 1);
error_reporting(E_ALL);
$d = __DIR__ . '/pp-content/pp-modules/pp-gateways/';
$g = glob($d . '*', GLOB_ONLYDIR);
echo "total: " . count($g) . "<br>";
foreach ($g as $x) {
    $slug = basename($x);
    echo $slug . " : ";
    if (!file_exists($x . '/class.php')) { echo "no class.php<br>"; continue; }
    try {
        require_once $x . '/class.php';
        $c = str_replace(' ', '', ucwords(str_replace('-', ' ', $slug))) . 'Gateway';
        if (!class_exists($c)) { echo "CLASS MISSING ($c)<br>"; continue; }
        $o = new $c();
        $i = $o->info();
        echo "OK - " . $i['title'] . "<br>";
    } catch (Throwable $e) {
        echo "ERROR: " . $e->getMessage() . "<br>";
    }
}
