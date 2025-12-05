<?php
//start session 
require_once 'config/session_config.php';
startSecureSession();

require_once 'config/database.php';
$basePath = getBasePath();
header('Location: ' . $basePath . '/app/Controllers/LandingController.php');
exit();
?>