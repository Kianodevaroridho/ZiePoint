const mysql = require('mysql2');

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'db_sekolah'
});

db.query(
  "INSERT INTO guru (nip, nama, password) VALUES ('123456', 'Bapak Guru', 'password123')",
  (err, results) => {
    if (err) {
      console.error('Error:', err.message);
    } else {
      console.log('Insert success! ID:', results.insertId);
    }
    db.end();
  }
);
