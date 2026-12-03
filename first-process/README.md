# first-process

Process utilities for the [First programming language](https://home.first-pl.in): working directory, PID, sleep, and directory creation.

## Install

```bash
fir install first-process
```

## Usage

```first
import * "Prelude";
import * "process";

interaction main() -> Unit {
    let cwd = getCwd();
    let pid = getPid();
    println("cwd: " + cwd);
    println("pid: " + intToString(pid));

    let ok = makeDir("/tmp/my-output");
    if (ok) { println("created"); } else { println("already exists or failed"); };

    sleepMs(500);   // sleep 500 ms
}
```

## API

| Function | Signature | Description |
|----------|-----------|-------------|
| `getCwd` | `interaction() -> String` | Current working directory |
| `getPid` | `interaction() -> Int` | Process ID |
| `sleepMs` | `interaction(Int) -> Unit` | Sleep for N milliseconds |
| `makeDir` | `interaction(String) -> Bool` | Create a directory (returns `false` if it already exists or fails) |
