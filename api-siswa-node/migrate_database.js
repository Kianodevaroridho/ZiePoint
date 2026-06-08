const mysql = require('mysql2');

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'db_sekolah'
});

db.connect((err) => {
  if (err) {
    console.error('Gagal konek DB:', err.message);
    return;
  }
  console.log('Terhubung ke MySQL!');
  runMigrations();
});

function runMigrations() {
  const queries = [
    // 1. Tambah kolom password ke tabel siswa (jika belum ada)
    {
      check: "SHOW COLUMNS FROM siswa LIKE 'password'",
      action: "ALTER TABLE siswa ADD COLUMN password VARCHAR(255) NOT NULL DEFAULT 'siswa123'",
      desc: "Tambah kolom password ke tabel siswa"
    },
    // 2. Buat tabel guru (jika belum ada)
    {
      check: null,
      action: `CREATE TABLE IF NOT EXISTS guru (
        id INT AUTO_INCREMENT PRIMARY KEY,
        nip VARCHAR(50) UNIQUE NOT NULL,
        nama VARCHAR(255) NOT NULL,
        password VARCHAR(255) NOT NULL
      )`,
      desc: "Buat tabel guru"
    },
    // 3. Buat tabel jenis_catatan (jika belum ada)
    {
      check: null,
      action: `CREATE TABLE IF NOT EXISTS jenis_catatan (
        id_jenis INT AUTO_INCREMENT PRIMARY KEY,
        nama VARCHAR(255) NOT NULL,
        deskripsi TEXT,
        tipe ENUM('prestasi', 'pelanggaran') NOT NULL,
        poin INT NOT NULL DEFAULT 0,
        foto VARCHAR(500) DEFAULT NULL
      )`,
      desc: "Buat tabel jenis_catatan"
    },
    // 4. Buat tabel catatan_siswa (jika belum ada)
    {
      check: null,
      action: `CREATE TABLE IF NOT EXISTS catatan_siswa (
        id INT AUTO_INCREMENT PRIMARY KEY,
        id_siswa INT NOT NULL,
        id_guru INT NOT NULL,
        id_jenis INT NOT NULL,
        keterangan TEXT,
        foto_bukti VARCHAR(500) DEFAULT NULL,
        tanggal DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (id_siswa) REFERENCES siswa(id) ON DELETE CASCADE,
        FOREIGN KEY (id_guru) REFERENCES guru(id) ON DELETE CASCADE,
        FOREIGN KEY (id_jenis) REFERENCES jenis_catatan(id_jenis) ON DELETE CASCADE
      )`,
      desc: "Buat tabel catatan_siswa"
    },
    // 5. Insert guru default (jika belum ada)
    {
      check: "SELECT * FROM guru WHERE nip = '123456'",
      action: "INSERT INTO guru (nip, nama, password) VALUES ('123456', 'Bapak Guru', 'password123')",
      desc: "Insert guru default"
    },
    // 6. Update password siswa yang ada (set default password)
    {
      check: null,
      action: "UPDATE siswa SET password = 'siswa123' WHERE password = '' OR password IS NULL OR password = 'siswa123'",
      desc: "Set password default untuk siswa"
    }
  ];

  let completed = 0;

  function runNext() {
    if (completed >= queries.length) {
      console.log('\n✅ Semua migrasi selesai!');
      console.log('\nAkun Login:');
      console.log('  Guru  -> NIP: 123456, Password: password123');
      
      // Show existing siswa
      db.query("SELECT id, nama, kelas, nis FROM siswa", (err, rows) => {
        if (!err && rows.length > 0) {
          console.log('\n  Siswa yang ada:');
          rows.forEach(s => {
            console.log(`    -> NIS: ${s.nis}, Nama: ${s.nama}, Kelas: ${s.kelas}, Password: siswa123`);
          });
        }
        
        // Check jenis_catatan count
        db.query("SELECT COUNT(*) as count FROM jenis_catatan", (err2, rows2) => {
          if (!err2 && rows2[0].count === 0) {
            console.log('\n⚠️  Tabel jenis_catatan masih kosong!');
            console.log('    Jalankan setup_database.sql di phpMyAdmin untuk insert data prestasi & pelanggaran.');
          } else if (!err2) {
            console.log(`\n  Jenis catatan: ${rows2[0].count} data`);
          }
          db.end();
        });
      });
      return;
    }

    const q = queries[completed];
    console.log(`[${completed + 1}/${queries.length}] ${q.desc}...`);

    if (q.check) {
      db.query(q.check, (err, results) => {
        if (err || results.length === 0) {
          // Need to run action
          db.query(q.action, (err2) => {
            if (err2) {
              console.log(`   ⚠️ Skip: ${err2.message}`);
            } else {
              console.log(`   ✅ Berhasil!`);
            }
            completed++;
            runNext();
          });
        } else {
          console.log(`   ⏭️ Sudah ada, skip.`);
          completed++;
          runNext();
        }
      });
    } else {
      db.query(q.action, (err) => {
        if (err) {
          console.log(`   ⚠️ Skip: ${err.message}`);
        } else {
          console.log(`   ✅ Berhasil!`);
        }
        completed++;
        runNext();
      });
    }
  }

  runNext();
}
