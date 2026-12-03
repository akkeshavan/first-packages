# first-hash

Hash functions for the [First programming language](https://home.first-pl.in): SHA-256, djb2, and sdbm.

Pure First for djb2/sdbm; SHA-256 is backed by a lightweight stdlib implementation.

## Install

```bash
fir install first-hash
```

## Usage

```first
import * "Prelude";
import * "hash";

interaction main() -> Unit {
    let digest = sha256sum("hello");
    println(digest);   // 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824

    let h1 = djb2("hello");
    let h2 = sdbm("hello");
    println(intToString(h1));
    println(intToString(h2));
}
```

## API

| Function | Signature | Description |
|----------|-----------|-------------|
| `sha256sum` | `function(String) -> String` | SHA-256 hex digest (64 hex chars) |
| `djb2` | `interaction(String) -> Int` | djb2 hash — fast, non-cryptographic |
| `sdbm` | `interaction(String) -> Int` | sdbm hash — fast, non-cryptographic |

## Notes

- `sha256sum` returns a lowercase hex string of exactly 64 characters.
- `djb2` and `sdbm` are suitable for hash tables and checksums; not for security use.
