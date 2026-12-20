const bcrypt = require('bcrypt');

const password = 'Platform@2026!Admin';
const hash = bcrypt.hashSync(password, 12);

console.log('=== NEW PASSWORD ===');
console.log('Password:', password);
console.log('Length:', password.length, 'characters');
console.log('');
console.log('=== BCRYPT HASH ===');
console.log(hash);
console.log('');
console.log('=== DATABASE UPDATE SQL ===');
console.log(`UPDATE "User" SET "passwordHash" = '${hash}' WHERE email = 'joyman@rocketmail.com';`);
