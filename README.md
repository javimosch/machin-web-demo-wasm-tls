# machin-web-demo-wasm-tls

A reactive counter compiled to WebAssembly, served — HTML shell **and**
`.wasm` binary both — by the same [machin](https://github.com/javimosch/machin)
process, over native TLS (`serve_tls`, v0.92.0). No reverse proxy, no Node,
no separate static file server: one HTTPS binary is the whole frontend
stack. `serve_tls` and the reactive wasm target had never been exercised
together before this demo.

```bash
./gen-cert.sh
./build.sh
./app                                   # serving on :8445
```

Open `https://127.0.0.1:8445/` (accept the self-signed cert warning).

## What this actually tests

`ok_wasm(read_file_bytes(...))` — serving a binary response, NUL bytes and
all — was added in the same PR as `serve_tls` itself, but had never been
exercised end to end with a real wasm module over a real TLS connection. It
works: the ~986 KB `app.wasm` downloads **byte-identical** (verified with
`sha256sum` against the on-disk file) through the TLS-terminating response
path, then a real browser instantiates it and runs it — signals, a computed
value, and DOM patching all fire correctly on click.

## A real mistake caught along the way (not a machin bug)

`client.src` composes `framework/reactive.src`, which declares its **entire**
`extern "env"` DOM-op surface unconditionally — `dom_mount`, `dom_patch`,
`list_insert`, `list_remove`, `list_order` — even though this counter only
ever calls `mount`/`slot`/`computed`, never `list()`. The first version of
`index.html` here only implemented the two ops the app actually uses, on the
(wrong) assumption that unused imports wouldn't need a stub. It failed
immediately:

```
LinkError: WebAssembly.instantiate(): Import #3 "env" "list_remove": function import requires a callable
```

wasm import resolution happens at **link time**, not lazily — every import a
module *declares* must be satisfied, whether or not the running code path
ever calls it. Fixed by adding three no-op stubs. Not a machin defect (the
module correctly declared what it needs), but an easy mistake for a
composed-framework consumer to make, so it's documented here rather than
silently fixed and forgotten.

Built with [machin](https://github.com/javimosch/machin) · part of
[awesome-machin](https://github.com/javimosch/awesome-machin).
