const express = require("express");
const mysql = require("mysql2");
const cors = require("cors");
const multer = require("multer");
const path = require("path");
const fs = require("fs");
const os = require("os");

const app = express();
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Serve uploaded files statically
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

// Multer config for file uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const dir = path.join(__dirname, "uploads");
    if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
    cb(null, dir);
  },
  filename: (req, file, cb) => {
    const uniqueName = Date.now() + "-" + Math.round(Math.random() * 1e9) + path.extname(file.originalname);
    cb(null, uniqueName);
  },
});
const upload = multer({ storage });

// --- KONEKSI KE MYSQL HOSTING ---
const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "db_sekolah",
});

db.connect((err) => {
  if (err) {
    console.error("Database Tidak Terhubung!", err);
    return;
  }
  console.log("Terhubung ke MySQL!");
});

// --- ROUTES ---

// =============================================
// AUTH - Login Siswa
// =============================================
app.post("/login", (req, res) => {
  const { nis, password } = req.body;
  const sql = "SELECT * FROM siswa WHERE nis = ? AND password = ?";
  db.query(sql, [nis, password], (err, results) => {
    if (err) return res.status(500).send(err);
    if (results.length > 0) {
      res.json({ success: true, message: "Login berhasil", role: "siswa", data: results[0] });
    } else {
      res.status(401).json({ success: false, message: "NIS atau Password salah" });
    }
  });
});

// =============================================
// AUTH - Login Guru
// =============================================
app.post("/login_guru", (req, res) => {
  const { nip, password } = req.body;
  const sql = "SELECT * FROM guru WHERE nip = ? AND password = ?";
  db.query(sql, [nip, password], (err, results) => {
    if (err) return res.status(500).send(err);
    if (results.length > 0) {
      res.json({ success: true, message: "Login Guru berhasil", role: "guru", data: results[0] });
    } else {
      res.status(401).json({ success: false, message: "NIP atau Password salah" });
    }
  });
});

// =============================================
// SISWA - CRUD
// =============================================

// 1. Get All Siswa
app.get("/siswa", (req, res) => {
  db.query("SELECT * FROM siswa", (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// 2. Post Siswa (Tambah Data)
app.post("/siswa", (req, res) => {
  const { nama, kelas, nis, password } = req.body;
  const sql = "INSERT INTO siswa (nama, kelas, nis, password) VALUES (?, ?, ?, ?)";
  db.query(sql, [nama, kelas, nis, password], (err, result) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "Data masuk!", id: result.insertId });
  });
});

// 3. Update Siswa
app.put("/siswa/:id", (req, res) => {
  const { id } = req.params;
  const { nama, kelas, nis, password } = req.body;
  let sql = "UPDATE siswa SET nama = ?, kelas = ?, nis = ?";
  let params = [nama, kelas, nis];
  if (password) {
    sql += ", password = ?";
    params.push(password);
  }
  sql += " WHERE id = ?";
  params.push(id);
  db.query(sql, params, (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "Data diupdate!" });
  });
});

// 4. Delete Siswa
app.delete("/siswa/:id", (req, res) => {
  const { id } = req.params;
  db.query("DELETE FROM siswa WHERE id = ?", [id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "Data dihapus!" });
  });
});

// =============================================
// JENIS CATATAN - Get by tipe (prestasi/pelanggaran)
// =============================================
app.get("/jenis_catatan/:tipe", (req, res) => {
  const { tipe } = req.params;
  const sql = "SELECT * FROM jenis_catatan WHERE tipe = ?";
  db.query(sql, [tipe], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// =============================================
// CATATAN SISWA - Guru memberikan point ke siswa
// =============================================

// POST - Guru input catatan baru (prestasi/pelanggaran) ke siswa (with file upload)
app.post("/catatan_siswa/upload", upload.single("foto_bukti"), (req, res) => {
  const { id_siswa, id_guru, id_jenis, keterangan } = req.body;
  const foto_bukti = req.file ? `/uploads/${req.file.filename}` : null;

  const sql = "INSERT INTO catatan_siswa (id_siswa, id_guru, id_jenis, keterangan, foto_bukti) VALUES (?, ?, ?, ?, ?)";
  db.query(sql, [id_siswa, id_guru, id_jenis, keterangan || null, foto_bukti], (err, result) => {
    if (err) return res.status(500).send(err);
    res.json({ success: true, message: "Catatan berhasil ditambahkan!", id: result.insertId });
  });
});

// POST - Guru input catatan baru (JSON body, no file)
app.post("/catatan_siswa", (req, res) => {
  const { id_siswa, id_guru, id_jenis, keterangan } = req.body;

  const sql = "INSERT INTO catatan_siswa (id_siswa, id_guru, id_jenis, keterangan) VALUES (?, ?, ?, ?)";
  db.query(sql, [id_siswa, id_guru, id_jenis, keterangan || null], (err, result) => {
    if (err) return res.status(500).send(err);
    res.json({ success: true, message: "Catatan berhasil ditambahkan!", id: result.insertId });
  });
});

// GET - Riwayat catatan per siswa (untuk siswa melihat poinnya sendiri)
app.get("/catatan_siswa/:id_siswa", (req, res) => {
  const { id_siswa } = req.params;
  const sql = `
    SELECT cs.*, jc.nama as nama_jenis, jc.deskripsi, jc.tipe, jc.poin, jc.foto as foto_jenis,
           g.nama as nama_guru
    FROM catatan_siswa cs
    JOIN jenis_catatan jc ON cs.id_jenis = jc.id_jenis
    JOIN guru g ON cs.id_guru = g.id_guru
    WHERE cs.id_siswa = ?
    ORDER BY cs.tanggal DESC
  `;
  db.query(sql, [id_siswa], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// GET - Ringkasan total poin siswa
app.get("/catatan_siswa/:id_siswa/ringkasan", (req, res) => {
  const { id_siswa } = req.params;
  const sql = `
    SELECT 
      COALESCE(SUM(CASE WHEN jc.tipe = 'prestasi' THEN jc.poin ELSE 0 END), 0) as total_prestasi,
      COALESCE(SUM(CASE WHEN jc.tipe = 'pelanggaran' THEN jc.poin ELSE 0 END), 0) as total_pelanggaran,
      COUNT(CASE WHEN jc.tipe = 'prestasi' THEN 1 END) as jumlah_prestasi,
      COUNT(CASE WHEN jc.tipe = 'pelanggaran' THEN 1 END) as jumlah_pelanggaran
    FROM catatan_siswa cs
    JOIN jenis_catatan jc ON cs.id_jenis = jc.id_jenis
    WHERE cs.id_siswa = ?
  `;
  db.query(sql, [id_siswa], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results[0]);
  });
});

// GET - Riwayat catatan yang diberikan oleh guru tertentu
app.get("/catatan_guru/:id_guru", (req, res) => {
  const { id_guru } = req.params;
  const sql = `
    SELECT cs.*, jc.nama as nama_jenis, jc.deskripsi, jc.tipe, jc.poin, jc.foto as foto_jenis,
           s.nama as nama_siswa, s.kelas, s.nis
    FROM catatan_siswa cs
    JOIN jenis_catatan jc ON cs.id_jenis = jc.id_jenis
    JOIN siswa s ON cs.id_siswa = s.id
    WHERE cs.id_guru = ?
    ORDER BY cs.tanggal DESC
  `;
  db.query(sql, [id_guru], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// DELETE - Hapus catatan (guru only)
app.delete("/catatan_siswa/:id", (req, res) => {
  const { id } = req.params;
  db.query("DELETE FROM catatan_siswa WHERE id = ?", [id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ success: true, message: "Catatan dihapus!" });
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, "0.0.0.0", () => {
  const networks = os.networkInterfaces();
  let localIp = "localhost";
  Object.keys(networks).forEach((name) => {
    networks[name].forEach((net) => {
      if (net.family === "IPv4" && !net.internal) localIp = net.address;
    });
  });
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`📱 IP Lokal: http://${localIp}:${PORT}`);
});