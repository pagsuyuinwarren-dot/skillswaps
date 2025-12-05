<?php
session_start();
session_destroy();
header('Location: /Pagsuyuin/app/Views/student_dashboard.php');
exit();
?>
