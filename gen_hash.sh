#!/bin/bash
cd /app
/usr/local/bin/node -e 'const bcryptjs = require("bcryptjs"); bcryptjs.hash("Platform@123!", 12).then(h => console.log(h));'
