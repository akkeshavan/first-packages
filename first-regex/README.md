# first-regex

Regular expressions for the [First programming language](https://home.first-pl.in).

Pure-First NFA engine — no FFI required. Supports most common regex syntax.

## Install

```bash
fir add first-regex
fir install
```

## Usage

```first
import * "Regex";

interaction main() -> Unit {
    // Full match
    let ok = matches("[a-z]+", "hello");        // true

    // Search anywhere in string
    let found = search("[0-9]+", "price: 42");  // true

    // Find first match span
    let span = find("[0-9]+", "code: 404");     // Some({start:6, end:9})

    // Replace first match
    let r1 = replace("[0-9]+", "NUM", "item 42 costs 7");  // "item NUM costs 7"

    // Replace all matches
    let r2 = replaceAll("[aeiou]", "*", "hello");           // "h*ll*"
}
```

## Supported syntax

| Pattern | Meaning |
|---|---|
| `abc` | Literal characters |
| `.` | Any single character |
| `^` | Start of string |
| `$` | End of string |
| `r*` | Zero or more of r |
| `r+` | One or more of r |
| `r?` | Zero or one of r |
| `r1\|r2` | r1 or r2 |
| `(r)` | Group |
| `[abc]` | Character class |
| `[a-z]` | Character range |
| `[^abc]` | Negated class |
| `\\.` | Escaped literal |

## API

| Function | Signature | Description |
|---|---|---|
| `matches` | `function(String, String) -> Bool` | Full-string match |
| `search` | `function(String, String) -> Bool` | Match anywhere |
| `find` | `function(String, String) -> Option<{start,end}>` | First match span |
| `replace` | `function(String, String, String) -> String` | Replace first |
| `replaceAll` | `function(String, String, String) -> String` | Replace all |
| `compile` | `function(String) -> RegexNode` | Pre-compile a pattern |

## Tests

```bash
fir test
```
