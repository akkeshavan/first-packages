# first-packages

The official package index for the [First programming language](https://home.first-pl.in).

## Installing a package

```bash
fir add first-json
fir install
```

## Publishing a package

1. Tag a release on your package's GitHub repo: `git tag v0.1.0 && git push origin v0.1.0`
2. Create a GitHub release with a source tarball attached
3. Run `fir publish` from your package directory (requires `gh` CLI and a GitHub token)

`fir publish` opens a PR to this repo automatically — maintainers review and merge.

## Index format

Each entry in `packages.json`:

```json
{
  "packages": {
    "first-json": {
      "description": "JSON encode/decode for First",
      "author": "akkeshavan",
      "repo": "akkeshavan/first-json",
      "license": "MIT",
      "latest": "0.1.0",
      "versions": {
        "0.1.0": {
          "url": "https://github.com/akkeshavan/first-json/releases/download/v0.1.0/first-json-0.1.0.tar.gz",
          "sha256": "...",
          "deps": {}
        }
      }
    }
  }
}
```

## Browse packages

[home.first-pl.in/#packages](https://home.first-pl.in/#packages)
