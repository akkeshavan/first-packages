# first-check

Property-based testing for the [First programming language](https://home.first-pl.in), inspired by Haskell's QuickCheck.

Write properties that should hold for all inputs; first-check runs them hundreds of times with random data and reports failures.

## Install

```bash
fir add first-check   # also installs first-rand
fir install
```

## Usage

```first
import * "Check";

interaction main() -> Unit {
    // commutativity of addition
    let r1 = checkBool("add commutative", function() -> Bool {
        let a = genInt(-100, 100);
        let b = genInt(-100, 100);
        return a + b == b + a;
    }, 200);

    // string length is non-negative
    let r2 = checkBool("strlen >= 0", function() -> Bool {
        let s = genString(50);
        return strLength(s) >= 0;
    }, 100);

    runSuite([
        { name: "add commutative", result: r1 },
        { name: "strlen >= 0",    result: r2 }
    ]);
    // exits 0 on all pass, 1 on any failure
}
```

## API

### Running properties

| Function | Signature | Description |
|---|---|---|
| `checkBool` | `interaction(String, interaction()->Bool, Int) -> CheckResult` | Run property N times |
| `runSuite` | `interaction(Array<{name,result}>) -> Unit` | Print results and exit |
| `passed` | `function(CheckResult) -> Bool` | Did it pass? |
| `reportResult` | `interaction(CheckResult) -> Unit` | Print one result |

### Generators

| Generator | Description |
|---|---|
| `genInt(lo, hi)` | Random Int in [lo, hi] |
| `genBool()` | Random Bool |
| `genString(maxLen)` | Random printable ASCII string |
| `genArray(gen, maxLen)` | Random array using gen |
| `genChoice(options)` | Random element from array |

### `CheckResult`

```first
type CheckResult =
    Passed({ trials: Int })
  | Failed({ trial: Int, seed: Int, message: String });
```

## Notes

- Each trial re-seeds the PRNG with a deterministic seed derived from the trial number, so failures are reproducible.
- Shrinking is not yet implemented; planned for v0.2.

## Tests

```bash
fir test
```
