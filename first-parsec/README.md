# first-parsec

Parser combinators for the [First programming language](https://home.first-pl.in), inspired by Haskell's Parsec.

Parsers are values that thread a string position, composable via combinators. No closures needed in the typical use case.

## Install

```bash
fir add first-parsec
fir install
```

## Usage

```first
import * "Parsec";

// Parse a comma-separated list of integers: "1,2,3"
let pNumList = pSepBy(pInt(), pChar(","));
let result   = runParser(pNumList, "1,2,3");

// Parse a parenthesised integer: "(42)"
let pParens = pBetween(pChar("("), pInt(), pChar(")"));

// Parse one or more lowercase words separated by spaces
let pWord  = pMany1(pLetter());
let pWords = pSepBy(pWord, pSpace());
```

## API

### Running a parser

| Function | Description |
|---|---|
| `runParser(p, input)` | Run parser p on input string; returns `ParseResult<A>` |

### `ParseResult<A>`

```first
type ParseResult<A> =
    ParseOk({ value: A, pos: Int })
  | ParseFail(String);
```

### Primitive parsers

| Parser | Matches |
|---|---|
| `pChar(c)` | Exactly character `c` |
| `pString(s)` | Exactly string `s` |
| `pDigit()` | `0`–`9` |
| `pLetter()` | `a`–`z`, `A`–`Z` |
| `pAlphaNum()` | Letter or digit |
| `pSpace()` | Whitespace character |
| `pAnyChar()` | Any single character |
| `pEof()` | End of input |
| `pInt()` | Integer (one or more digits) |
| `pReturn(v)` | Always succeeds, returns `v` |
| `pFail(msg)` | Always fails with `msg` |

### Combinators

| Combinator | Description |
|---|---|
| `pAlt(a, b)` | Try `a`; if it fails, try `b` |
| `pMany(p)` | Zero or more `p` → `Array` |
| `pMany1(p)` | One or more `p` → `Array` |
| `pMap(p, f)` | Transform result with `f` |
| `pBind(p, f)` | Sequence: result of `p` feeds into next parser |
| `pThen(a, b)` | Run `a` then `b`, keep `b` result |
| `pLeft(a, b)` | Run `a` then `b`, keep `a` result |
| `pSepBy(p, sep)` | Zero or more `p` separated by `sep` |
| `pSepBy1(p, sep)` | One or more `p` separated by `sep` |
| `pBetween(open, p, close)` | `open` then `p` then `close`, return `p` |
| `pLexeme(p)` | Skip leading whitespace then run `p` |
| `pSpaces()` | Zero or more whitespace characters |

## Tests

```bash
fir test
```
