# first-sqlite

SQLite3 bindings for the [First programming language](https://home.first-pl.in).

Open databases, execute statements, and run queries — all via a simple handle-based API.

## System dependency

SQLite3 must be installed on the host:

```bash
# macOS
brew install sqlite3

# Ubuntu / Debian
sudo apt install libsqlite3-dev
```

## Install

```bash
fir install first-sqlite
```

## Usage

```first
import * "Prelude";
import * "SQLite";

interaction main() -> Unit {
    match dbOpen(":memory:") {
        None    => println("failed to open"),
        Some(h) => {
            dbExec(h, "CREATE TABLE users (id INTEGER, name TEXT)");
            dbExec(h, "INSERT INTO users VALUES (1, 'Alice')");
            dbExec(h, "INSERT INTO users VALUES (2, 'Bob')");

            let rows = dbQuery(h, "SELECT name FROM users ORDER BY id");
            // rows is Array<String> — each SELECT column is one element
            println(strJoin(rows, ", "));   // Alice, Bob

            let rowid = dbLastRowid(h);
            println("last rowid: " + intToString(rowid));
            dbClose(h);
        }
    };
}
```

## API

| Function | Signature | Description |
|----------|-----------|-------------|
| `dbOpen` | `interaction(String) -> Option<Int>` | Open (or create) a database; `None` on failure |
| `dbClose` | `interaction(Int) -> Unit` | Close the database handle |
| `dbExec` | `interaction(Int, String) -> Bool` | Execute a non-query statement; `false` on error |
| `dbQuery` | `interaction(Int, String) -> Array<String>` | Run a SELECT; returns all column values row-by-row |
| `dbErrMsg` | `interaction(Int) -> String` | Last error message for the handle |
| `dbLastRowid` | `interaction(Int) -> Int` | rowid of the last INSERT |

## Notes

- `dbQuery` returns a flat `Array<String>` — for a 3-column result with 2 rows you get 6 elements: `[row0col0, row0col1, row0col2, row1col0, row1col1, row1col2]`.
- Use `":memory:"` for an in-memory database.
- This is an FFI package — it links against the system `libsqlite3`.
