# first-cli

Command-line argument parsing for the [First programming language](https://home.first-pl.in).

Supports `--long-flag`, `-s` (short aliases), `--option value`, positional arguments, `--` separator, defaults, and auto-generated help.

## Install

```bash
fir add first-cli
fir install
```

## Usage

```first
import * "Cli";
import * "OS";

interaction main() -> Unit {
    let flagSpecs = [
        { name: "verbose", short: "v", description: "Enable verbose output" },
        { name: "dry-run", short: "n", description: "Dry run mode" }
    ];
    let optSpecs = [
        { name: "output", short: "o", description: "Output file", default: "out.txt" },
        { name: "count",  short: "c", description: "Repeat count", default: "1" }
    ];

    let args = getArgs();
    let r = parse(flagSpecs, optSpecs, args);

    if (arrayLength(r.errors) > 0) {
        printHelp("myapp", "Does something useful", flagSpecs, optSpecs);
        exitProgram(1);
    };

    let verbose = hasFlag(r, "verbose");
    let outFile = getOption(r, "output", "out.txt");
    let files   = r.positional;   // Array<String>

    if (verbose) { println("Writing to: " ++ outFile); };
}
```

## API

| Function | Description |
|---|---|
| `parse(flags, opts, args)` | Parse `Array<String>` into `ParsedArgs` |
| `hasFlag(r, name)` | `Bool` — was this boolean flag set? |
| `getOption(r, name, default)` | `String` value of an option |
| `printHelp(name, desc, flags, opts)` | Print usage to stdout |

### `ParsedArgs` fields

| Field | Type | Description |
|---|---|---|
| `flags` | `Array<String>` | Names of set boolean flags |
| `options` | `Array<{name,value}>` | Key-value option pairs |
| `positional` | `Array<String>` | Non-flag arguments |
| `errors` | `Array<String>` | Parse errors |

## Tests

```bash
fir test
```
