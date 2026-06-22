<?php
defined('BASEPATH') OR exit('No direct script access allowed');

/**
 * BBW Recruitment — REST API Controller
 * File: application/controllers/Api.php
 *
 * Tambahkan controller ini ke project CI3 kamu.
 * Semua endpoint diakses via /api/{endpoint}
 */
class Api extends CI_Controller {

    private $allowed_roles = ['admin', 'hrd', 'trainer', 'pelamar'];

    public function __construct() {
        parent::__construct();
        $this->load->model(['User_model', 'Lowongan_model', 'Lamaran_model',
                            'Berkas_model', 'Interview_model', 'Training_model',
                            'Notifikasi_model']);
        header('Content-Type: application/json');
        header('Access-Control-Allow-Origin: *');
        header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
        header('Access-Control-Allow-Headers: Content-Type, X-Auth-Token');
        if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
            http_response_code(200);
            exit();
        }
    }

    // ─── AUTH ─────────────────────────────────────────────────────────────────

    public function auth_login_post() {
        $input = json_decode(file_get_contents('php://input'), true);
        $email    = $input['email'] ?? '';
        $password = $input['password'] ?? '';

        if (empty($email) || empty($password)) {
            return $this->_fail('Email dan password wajib diisi');
        }

        $user = $this->db->get_where('pengguna',
            ['email' => $email, 'status' => 'aktif'])->row_array();

        if (!$user || !password_verify($password, $user['password'])) {
            return $this->_fail('Email atau password salah', 401);
        }

        // Generate token
        $token = bin2hex(random_bytes(32));
        $this->db->update('pengguna',
            ['api_token' => $token, 'token_created' => date('Y-m-d H:i:s')],
            ['id' => $user['id']]);

        unset($user['password']);
        return $this->_success([
            'token' => $token,
            'user'  => $user,
        ]);
    }

    public function auth_register_post() {
        $input = json_decode(file_get_contents('php://input'), true);
        $required = ['nama', 'email', 'telepon', 'password'];
        foreach ($required as $f) {
            if (empty($input[$f])) return $this->_fail("Field $f wajib diisi");
        }

        $exists = $this->db->get_where('pengguna',
            ['email' => $input['email']])->num_rows();
        if ($exists) return $this->_fail('Email sudah terdaftar');

        $this->db->insert('pengguna', [
            'nama'     => $input['nama'],
            'email'    => $input['email'],
            'telepon'  => $input['telepon'],
            'password' => password_hash($input['password'], PASSWORD_BCRYPT),
            'role'     => 'pelamar',
            'status'   => 'aktif',
            'created_at' => date('Y-m-d H:i:s'),
        ]);

        return $this->_success([], 'Akun berhasil dibuat');
    }

    // ─── DASHBOARD ────────────────────────────────────────────────────────────

    public function admin_dashboard_get() {
        $this->_requireRole(['admin']);
        return $this->_success([
            'total_pengguna'   => $this->db->count_all('pengguna'),
            'lowongan_aktif'   => $this->db->get_where('lowongan', ['status' => 'aktif'])->num_rows(),
            'total_lamaran'    => $this->db->count_all('lamaran'),
            'total_interview'  => $this->db->count_all('interview'),
            'total_training'   => $this->db->count_all('training'),
            'total_peserta'    => $this->db->count_all('peserta_training'),
            'chart_lamaran'    => $this->_chartLamaran(),
        ]);
    }

    public function hrd_dashboard_get() {
        $this->_requireRole(['admin', 'hrd']);
        return $this->_success([
            'lowongan_aktif'   => $this->db->get_where('lowongan', ['status' => 'aktif'])->num_rows(),
            'lamaran_baru'     => $this->db->get_where('lamaran', ['status' => 'pending'])->num_rows(),
            'jadwal_interview' => $this->db->get_where('interview', ['status' => 'terjadwal'])->num_rows(),
            'kandidat_lulus'   => $this->db->get_where('interview', ['hasil' => 'lulus'])->num_rows(),
        ]);
    }

    public function trainer_dashboard_get() {
        $this->_requireRole(['admin', 'trainer']);
        return $this->_success([
            'total_training'   => $this->db->count_all('training'),
            'total_materi'     => $this->db->count_all('materi_training'),
            'peserta_aktif'    => $this->db->get_where('peserta_training', ['status' => 'aktif'])->num_rows(),
            'peserta_selesai'  => $this->db->get_where('peserta_training', ['status' => 'selesai'])->num_rows(),
        ]);
    }

    public function pelamar_dashboard_get() {
        $user = $this->_requireAuth();
        $uid = $user['id'];
        return $this->_success([
            'total_lamaran' => $this->db->get_where('lamaran', ['pengguna_id' => $uid])->num_rows(),
            'menunggu'      => $this->db->get_where('lamaran', ['pengguna_id' => $uid, 'status' => 'pending'])->num_rows(),
            'interview'     => $this->db->query("SELECT COUNT(*) c FROM interview i JOIN lamaran l ON l.id=i.lamaran_id WHERE l.pengguna_id=?", [$uid])->row()->c,
            'diterima'      => $this->db->get_where('lamaran', ['pengguna_id' => $uid, 'status' => 'diterima'])->num_rows(),
        ]);
    }

    // ─── LOWONGAN ─────────────────────────────────────────────────────────────

    public function lowongan_get() {
        $this->_requireAuth();
        $data = $this->db->order_by('created_at', 'DESC')->get('lowongan')->result_array();
        return $this->_success($data);
    }

    public function lowongan_detail_get($id) {
        $this->_requireAuth();
        $data = $this->db->get_where('lowongan', ['id' => $id])->row_array();
        if (!$data) return $this->_fail('Lowongan tidak ditemukan', 404);
        return $this->_success($data);
    }

    // ─── LAMARAN ──────────────────────────────────────────────────────────────

    public function lamaran_get() {
        $user = $this->_requireAuth();
        if (in_array($user['role'], ['admin', 'hrd'])) {
            $data = $this->db->select('l.*, u.nama nama_pelamar, lw.judul judul_lowongan')
                ->from('lamaran l')
                ->join('pengguna u', 'u.id = l.pengguna_id')
                ->join('lowongan lw', 'lw.id = l.lowongan_id')
                ->order_by('l.created_at', 'DESC')
                ->get()->result_array();
        } else {
            $data = $this->db->select('l.*, lw.judul judul_lowongan')
                ->from('lamaran l')
                ->join('lowongan lw', 'lw.id = l.lowongan_id')
                ->where('l.pengguna_id', $user['id'])
                ->order_by('l.created_at', 'DESC')
                ->get()->result_array();
        }
        return $this->_success($data);
    }

    public function lamaran_apply_post() {
        $user = $this->_requireRole(['pelamar']);
        $input = json_decode(file_get_contents('php://input'), true);
        $lowongan_id = $input['lowongan_id'] ?? null;
        if (!$lowongan_id) return $this->_fail('ID lowongan wajib diisi');

        $exists = $this->db->get_where('lamaran',
            ['pengguna_id' => $user['id'], 'lowongan_id' => $lowongan_id])->num_rows();
        if ($exists) return $this->_fail('Anda sudah melamar pada posisi ini');

        $this->db->insert('lamaran', [
            'pengguna_id'   => $user['id'],
            'lowongan_id'   => $lowongan_id,
            'status'        => 'pending',
            'tanggal_lamar' => date('Y-m-d'),
            'created_at'    => date('Y-m-d H:i:s'),
        ]);

        return $this->_success([], 'Lamaran berhasil dikirim!');
    }

    // ─── INTERVIEW ────────────────────────────────────────────────────────────

    public function interview_get() {
        $user = $this->_requireAuth();
        if (in_array($user['role'], ['admin', 'hrd'])) {
            $data = $this->db->select('i.*, u.nama nama_pelamar, lw.judul judul_lowongan')
                ->from('interview i')
                ->join('lamaran l', 'l.id = i.lamaran_id')
                ->join('pengguna u', 'u.id = l.pengguna_id')
                ->join('lowongan lw', 'lw.id = l.lowongan_id')
                ->order_by('i.tanggal', 'DESC')
                ->get()->result_array();
        } else {
            $data = $this->db->select('i.*, lw.judul judul_lowongan')
                ->from('interview i')
                ->join('lamaran l', 'l.id = i.lamaran_id')
                ->join('lowongan lw', 'lw.id = l.lowongan_id')
                ->where('l.pengguna_id', $user['id'])
                ->order_by('i.tanggal', 'DESC')
                ->get()->result_array();
        }
        return $this->_success($data);
    }

    // ─── TRAINING ─────────────────────────────────────────────────────────────

    public function training_get() {
        $user = $this->_requireAuth();
        if (in_array($user['role'], ['admin', 'trainer'])) {
            $data = $this->db->get('training')->result_array();
        } else {
            // Pelamar/HRD: hanya yang terdaftar
            $data = $this->db->select('t.*, pt.status, pt.nilai_akhir,
                    (SELECT COUNT(*) FROM progres_training pr WHERE pr.peserta_id=pt.id AND pr.selesai=1) /
                    NULLIF((SELECT COUNT(*) FROM materi_training WHERE training_id=t.id),0) progres')
                ->from('training t')
                ->join('peserta_training pt', 'pt.training_id = t.id AND pt.pengguna_id = '.$user['id'], 'left')
                ->get()->result_array();
        }
        return $this->_success($data);
    }

    public function training_materi_get($training_id) {
        $user = $this->_requireAuth();
        $materi = $this->db->get_where('materi_training',
            ['training_id' => $training_id], 'urutan ASC')->result_array();

        // Cek progres jika pelamar
        if ($user['role'] === 'pelamar') {
            $pt = $this->db->get_where('peserta_training',
                ['training_id' => $training_id, 'pengguna_id' => $user['id']])->row_array();
            if ($pt) {
                $progres = $this->db->get_where('progres_training',
                    ['peserta_id' => $pt['id']])->result_array();
                $progresMap = array_column($progres, 'selesai', 'materi_id');
                foreach ($materi as &$m) {
                    $m['selesai'] = ($progresMap[$m['id']] ?? 0) == 1;
                }
            }
        }

        return $this->_success($materi);
    }

    // ─── BERKAS ───────────────────────────────────────────────────────────────

    public function berkas_get() {
        $user = $this->_requireAuth();
        if (in_array($user['role'], ['admin', 'hrd'])) {
            $data = $this->db->select('b.*, u.nama nama_pelamar')
                ->from('berkas b')
                ->join('pengguna u', 'u.id = b.pengguna_id')
                ->get()->result_array();
        } else {
            $data = $this->db->get_where('berkas',
                ['pengguna_id' => $user['id']])->result_array();
        }
        return $this->_success($data);
    }

    // ─── NOTIFIKASI ───────────────────────────────────────────────────────────

    public function notifikasi_get() {
        $user = $this->_requireAuth();
        $data = $this->db->where('pengguna_id', $user['id'])
            ->or_where('pengguna_id', null)
            ->order_by('created_at', 'DESC')
            ->limit(50)
            ->get('notifikasi')->result_array();
        return $this->_success($data);
    }

    // ─── PROFIL ───────────────────────────────────────────────────────────────

    public function profil_get() {
        $user = $this->_requireAuth();
        $data = $this->db->get_where('pengguna', ['id' => $user['id']])->row_array();
        unset($data['password'], $data['api_token']);
        return $this->_success($data);
    }

    // ─── HELPER ───────────────────────────────────────────────────────────────

    private function _requireAuth() {
        $token = $_SERVER['HTTP_X_AUTH_TOKEN'] ?? '';
        if (empty($token)) $this->_fail('Unauthorized', 401) && exit();
        $user = $this->db->get_where('pengguna', ['api_token' => $token, 'status' => 'aktif'])->row_array();
        if (!$user) { $this->_fail('Token tidak valid', 401); exit(); }
        return $user;
    }

    private function _requireRole(array $roles) {
        $user = $this->_requireAuth();
        if (!in_array($user['role'], $roles)) {
            $this->_fail('Akses ditolak', 403);
            exit();
        }
        return $user;
    }

    private function _success($data, $message = 'OK', $code = 200) {
        http_response_code($code);
        echo json_encode(['success' => true, 'message' => $message, 'data' => $data]);
    }

    private function _fail($message, $code = 400) {
        http_response_code($code);
        echo json_encode(['success' => false, 'message' => $message]);
    }

    private function _chartLamaran() {
        $rows = $this->db->query("
            SELECT DATE_FORMAT(created_at,'%b') bulan, COUNT(*) total
            FROM lamaran
            WHERE created_at >= DATE_SUB(NOW(), INTERVAL 6 MONTH)
            GROUP BY YEAR(created_at), MONTH(created_at)
            ORDER BY YEAR(created_at), MONTH(created_at)
        ")->result_array();
        return $rows;
    }

    // Route method ke fungsi yang benar
    public function _remap($method, $params = []) {
        $uri  = $this->router->fetch_uri();
        $verb = strtolower($_SERVER['REQUEST_METHOD']);
        // Build function name: path parts + verb
        $segments = array_filter(explode('/', trim($uri, '/')));
        array_shift($segments); // remove 'api'
        $fn = implode('_', $segments) . '_' . $verb;
        if (method_exists($this, $fn)) {
            return call_user_func_array([$this, $fn], $params);
        }
        return $this->_fail('Endpoint tidak ditemukan', 404);
    }
}
