# first-packages

The official package index for the [First programming language](https://home.first-pl.in).  
12 packages · all v0.1.0 · macOS arm64 + Linux x86_64

---

## Installing a package

```bash
fir install first-rand          # install from the registry by name
fir install ./my-local-lib      # install a local path dep during development
```

`fir install` clones the registry (this repo), resolves the package's subdir, and adds it
to your project's `fir.json` as a local path dep.

---

## Available packages

| Package | Description | Depends on |
|---------|-------------|------------|
| **first-rand** | Random numbers: `seedRand`, `nextInt`, `nextRange`, `nextBool`, `choiceStr` | — |
| **first-base64** | RFC 4648 Base64 `encode` / `decode` | — |
| **first-hash** | `sha256sum`, `djb2`, `sdbm` hash functions | — |
| **first-log** | Structured logging: `info`, `warn`, `logError`, `logField`, `logFields` | — |
| **first-cli** | CLI argument parsing: flags, key=value pairs, positional args | — |
| **first-collections** | Immutable BST Map (`DMap`) and Set | — |
| **first-parsec** | Parser combinators: `pInt`, `pChar`, `pMany`, `pAlt`, `runParser` | — |
| **first-regex** | Regex: `matches`, `search`, `replace`, `findSpan` | — |
| **first-process** | `getCwd`, `getPid`, `sleepMs`, `makeDir` | — |
| **first-sqlite** | SQLite3 bindings: `dbOpen`, `dbExec`, `dbQuery`, `dbClose` *(C FFI)* | system: `libsqlite3` |
| **first-check** | Property-based testing: `genInt`, `genBool`, `genString`, `checkReport` | first-rand |
| **first-uuid** | UUID v4: `uuidV4`, `isValidUUID` | first-rand |

---

## Publishing a pure First library

A pure First library contains only `.first` source files — no C code, no system libraries.

### 1. Create the library

```bash
mkdir first-mylib
cd first-mylib
```

Create `fir.json`:

```json
{
  "name": "first-mylib",
  "version": "0.1.0",
  "description": "One-line description",
  "author": "yourname",
  "license": "MIT",
  "main": "src/MyLib.first",
  "dependencies": {}
}
```

Write your module (use a PascalCase filename to match the import name):

```first
// src/MyLib.first
import * "Prelude";

export function greet(name: String) -> String {
    return "Hello, " + name + "!";
}
```

### 2. Build and test locally

```bash
fir build                       # compile to verify there are no errors
```

Create a small test project alongside to verify the API works end-to-end:

```bash
mkdir ../test-mylib && cd ../test-mylib
# write a main.first that imports MyLib, fir install ../first-mylib, fir run
```

### 3. Publish a release

```bash
fir publish --platform darwin-arm64    # on macOS
fir publish --platform linux-x86_64   # on Linux (or Docker)
```

This creates a `.fpkg` archive. Tag and push a GitHub release:

```bash
git tag v0.1.0 && git push origin v0.1.0
gh release create v0.1.0 *.fpkg
```

### 4. Submit a PR to this repo

Add an entry to `packages.json`:

```json
"first-mylib": {
  "version": "0.1.0",
  "description": "One-line description",
  "repo": "yourname/first-mylib",
  "docs": "https://github.com/yourname/first-mylib#readme",
  "main": "src/MyLib.first",
  "dependencies": {}
}
```

Open a PR to `akkeshavan/first-packages`. The maintainer will verify the package builds on both platforms before merging.

---

## Publishing a C wrapper library (FFI)

A C wrapper library links against a system C library and exposes it to First code.
`first-sqlite` is the reference implementation — study it in `first-sqlite/`.

### fir.json fields for FFI packages

```json
{
  "name": "first-mydb",
  "version": "0.1.0",
  "main": "src/MyDB.first",
  "linkLibs": ["mydb"],
  "cSources": ["c/mydb_wrapper.c"],
  "systemDeps": {
    "darwin": "brew install mydb",
    "linux-ubuntu": "apt install libmydb-dev"
  },
  "dependencies": {}
}
```

- **`linkLibs`** — system libraries passed as `-l<lib>` to the linker
- **`cSources`** — C files compiled to `.o` before linking; paths relative to the package root
- **`systemDeps`** — human-readable install instructions for each platform (not automated)

### Writing the C glue

The C file bridges the system library and First's runtime type representations.
First strings are null-terminated UTF-8 heap pointers; First `Int` is a 64-bit signed integer.

```c
// c/mydb_wrapper.c
#include <mydb.h>
#include <stdlib.h>
#include <string.h>

// First calls this as: interaction mydbOpen(path: String) -> Int
// Returns a handle (>= 0) on success, -1 on failure.
long long first_mydb_open(const char* path) {
    mydb_t* db = mydb_open(path, MYDB_READWRITE | MYDB_CREATE);
    if (!db) return -1;
    // Store in a simple handle table (see first-sqlite for a full example)
    return (long long)(uintptr_t)db;
}
```

### Writing the First side

Bodyless `interaction` declarations become `declare external` LLVM calls:

```first
// src/MyDB.first — no body = extern; function name must match the C symbol
interaction mydbOpen(path: String) -> Int;
interaction mydbClose(handle: Int) -> Unit;
interaction mydbQuery(handle: Int, sql: String) -> Array<String>;

export interaction dbOpen(path: String) -> Option<Int> {
    let h = mydbOpen(path);
    if (h < 0) { return None; } else { return Some(h); };
}
```

### Platform CI

Your release workflow needs to install the system library before building:

```yaml
- name: Install system deps (Linux)
  if: matrix.os == 'ubuntu-22.04'
  run: sudo apt-get install -y libmydb-dev

- name: Install system deps (macOS)
  if: startsWith(matrix.os, 'macos')
  run: brew install mydb
```

See `.github/workflows/release-first-sqlite.yml` for the complete reference workflow.

---

## Monorepo layout

All packages live as subdirectories of this repo:

```
first-packages/
  packages.json          # registry index
  first-rand/
    fir.json
    src/Rand.first
  first-sqlite/
    fir.json
    src/SQLite.first
    c/first_sqlite.c
  ...
```

Each package's `fir.json` specifies its `main` module (the entry-point `.first` file consumers import from).

---

## Browse packages

[home.first-pl.in/#packages](https://home.first-pl.in/#packages)
