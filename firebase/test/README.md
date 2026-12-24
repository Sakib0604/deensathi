# Firestore rule tests

`firebase/test/run.sh` starts the local Firestore emulator and runs
`rules.test.mjs` against `firebase/firestore.rules`. Nothing online is
touched: the project `demo-deensathi` exists only in the emulator. No npm
packages are needed (`emulator.mjs` talks to the emulator directly).
