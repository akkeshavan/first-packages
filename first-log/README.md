# first-log

Structured logging for the [First programming language](https://home.first-pl.in).

Four severity levels (Debug, Info, Warn, Error), level-gated output, and key=value field logging.

## Install

```bash
fir install first-log
```

## Usage

```first
import * "Prelude";
import * "log";

interaction main() -> Unit {
    info("server started");
    warn("disk usage above 80%");
    logField("request", "path", "/api/v1");
    logFields("user action", ["id=42", "action=login", "ip=127.0.0.1"]);

    // Level-gated: only prints if lvl >= minLvl
    logAt(LWarn, LInfo, "this prints");
    logAt(LDebug, LInfo, "this is suppressed");
}
```

## API

### Log levels

```first
type Level = LDebug | LInfo | LWarn | LError;
```

### Functions

| Function | Signature | Description |
|----------|-----------|-------------|
| `debug` | `interaction(String) -> Unit` | Print `[DEBUG] msg` |
| `info` | `interaction(String) -> Unit` | Print `[INFO]  msg` |
| `warn` | `interaction(String) -> Unit` | Print `[WARN]  msg` |
| `logError` | `interaction(String) -> Unit` | Print `[ERROR] msg` |
| `logField` | `interaction(String, String, String) -> Unit` | Print `[INFO]  msg key=value` |
| `logFields` | `interaction(String, Array<String>) -> Unit` | Print `[INFO]  msg k1=v1 k2=v2 …` |
| `logAt` | `interaction(Level, Level, String) -> Unit` | Print only when `lvl >= minLvl` |

## Notes

- All output goes to stdout via `println`.
- `logFields` joins the `pairs` array with spaces; each element should be a `"key=value"` string.
