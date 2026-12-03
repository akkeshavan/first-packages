# first-rand

Random number generation for the [First programming language](https://home.first-pl.in).

## Install

```bash
fir install first-rand
```

## Usage

```first
import * "Prelude";
import * "Rand";

interaction main() -> Unit {
    seedRand(42);                        // seed for reproducibility
    let n = nextInt();                   // raw random Int
    let b = nextBool();                  // random Bool
    let r = nextRange(1, 6);             // dice roll: Int in [1, 6]
    let w = choiceStr(["foo", "bar"]);   // random String element
    let i = choiceInt([10, 20, 30]);     // random Int element
}
```

## API

| Function | Signature | Description |
|----------|-----------|-------------|
| `seedRand` | `interaction(Int) -> Unit` | Seed the PRNG (uses libc `srand`) |
| `nextInt` | `interaction() -> Int` | Raw random Int (0 … RAND_MAX) |
| `nextBool` | `interaction() -> Bool` | Random Bool |
| `nextRange` | `interaction(Int, Int) -> Int` | Uniform Int in [lo, hi] |
| `choiceInt` | `interaction(Array<Int>) -> Int` | Pick a random Int element |
| `choiceStr` | `interaction(Array<String>) -> String` | Pick a random String element |

## Notes

- Uses libc `rand`/`srand` — same seed produces the same sequence.
- `RAND_MAX` is at least 32767; on most platforms it is 2³¹−1.
- Used by `first-uuid` and `first-check`.
