# first-uuid

UUID v4 generation and validation for the [First programming language](https://home.first-pl.in).

Depends on `first-rand` for random number generation.

## Install

```bash
fir install first-uuid   # also installs first-rand
```

## Usage

```first
import * "Prelude";
import * "uuid";

interaction main() -> Unit {
    let id = uuidV4();
    println(id);   // e.g. 550e8400-e29b-41d4-a716-446655440000

    if (isValidUUID(id)) {
        println("valid");
    } else {
        println("invalid");
    };
}
```

## API

| Function | Signature | Description |
|----------|-----------|-------------|
| `uuidV4` | `interaction() -> String` | Generate a random UUID v4 string |
| `isValidUUID` | `function(String) -> Bool` | Validate UUID format (`xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`) |

## Notes

- UUID format: 8-4-4-4-12 hex digits separated by hyphens (36 characters total).
- Randomness comes from `first-rand`; call `seedRand(seed)` from `Rand` before `uuidV4` for reproducible UUIDs.
