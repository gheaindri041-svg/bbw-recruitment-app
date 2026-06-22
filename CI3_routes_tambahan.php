<?php
// Tambahkan baris-baris ini ke application/config/routes.php
// Letakkan SEBELUM $route['(:any)'] = ... jika ada

// ─── BBW Mobile API Routes ────────────────────────────────────────────────────

// Auth
$route['api/auth/login']    = 'api/auth_login';
$route['api/auth/register'] = 'api/auth_register';

// Dashboard
$route['api/admin/dashboard']   = 'api/admin_dashboard';
$route['api/hrd/dashboard']     = 'api/hrd_dashboard';
$route['api/trainer/dashboard'] = 'api/trainer_dashboard';
$route['api/pelamar/dashboard'] = 'api/pelamar_dashboard';

// Lowongan
$route['api/lowongan']          = 'api/lowongan';
$route['api/lowongan/(:num)']   = 'api/lowongan_detail/$1';

// Lamaran
$route['api/lamaran']           = 'api/lamaran';
$route['api/lamaran/apply']     = 'api/lamaran_apply';

// Interview
$route['api/interview']         = 'api/interview';

// Training
$route['api/training']                      = 'api/training';
$route['api/training/(:num)/materi']        = 'api/training_materi/$1';

// Berkas
$route['api/berkas']            = 'api/berkas';

// Notifikasi
$route['api/notifikasi']        = 'api/notifikasi';

// Profil
$route['api/profil']            = 'api/profil';
