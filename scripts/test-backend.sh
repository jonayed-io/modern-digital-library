#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
npm --prefix backend/functions test
./backend/functions/node_modules/.bin/firebase emulators:exec --project demo-modern-library --only auth,firestore 'npm --prefix backend/functions run test:integration'
