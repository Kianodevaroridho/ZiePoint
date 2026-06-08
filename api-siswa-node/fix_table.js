const mysql = require('mysql2');

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'db_sekolah'
});

db.query('DROP TABLE IF EXISTS catatan_siswa', (err) => {
  if (err) {
    console.error('Error dropping table:', err);
    db.end();
    return;
  }
  
  const createSql = `
    CREATE TABLE catatan_siswa (
      id INT AUTO_INCREMENT PRIMARY KEY,
      id_siswa INT NOT NULL,
      id_guru INT NOT NULL,
      id_jenis INT NOT NULL,
      keterangan TEXT,
      foto_bukti VARCHAR(500) DEFAULT NULL,
      tanggal DATETIME DEFAULT CURRENT_TIMESTAMP
    )
  `;
  
  db.query(createSql, (err2) => {
    if (err2) {
      console.error('Error creating table:', err2);
    } else {
      console.log('Tabel catatan_siswa berhasil dibuat ulang!');
    }
    db.end();
  });
});
