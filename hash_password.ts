import bcrypt from "bcryptjs";

const password = "Platform@123!";
const hash = await bcrypt.hash(password, 12);

console.log("Password:", password);
console.log("Length:", password.length, "characters");
console.log("Hash:", hash);
console.log("");
console.log("SQL to update database:");
console.log(`UPDATE "User" SET "passwordHash" = '${hash}' WHERE email = 'joyman@rocketmail.com';`);
