# first-base64

RFC 4648 Base64 encode and decode for the [First programming language](https://home.first-pl.in).

Pure First — no FFI required.

## Install

```bash
fir install first-base64
```

## Usage

```first
import * "Prelude";
import * "base64";

interaction main() -> Unit {
    let enc = encode("Hello, First!");
    println(enc);    // SGVsbG8sIEZpcnN0IQ==

    match decode(enc) {
        Some(s) => println(s),   // Hello, First!
        None    => println("invalid base64")
    };
}
```

## API

| Function | Signature | Description |
|----------|-----------|-------------|
| `encode` | `function(String) -> String` | Encode to Base64 |
| `decode` | `function(String) -> Option<String>` | Decode from Base64; `None` on invalid input |

## Notes

- Standard Base64 alphabet (A–Z, a–z, 0–9, `+`, `/`) with `=` padding.
- Input and output are UTF-8 strings.
