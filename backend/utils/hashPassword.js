const bcrypt = require('bcryptjs');

const password = process.argv[2];

if (!password || password.length < 8) {
  console.error('Penggunaan: node utils/hashPassword.js "<password_minimal_8_karakter>"');
  process.exit(1);
}

const salt = bcrypt.genSaltSync(10);
const hash = bcrypt.hashSync(password, salt);
console.log(hash);
