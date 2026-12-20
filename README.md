# SinceX

SinceX is a small programming language with a C implementation and native builds.  
This repository distributes **binary releases** (no source/manual build flow in main).

## Contents

- [Installation](#installation)
- [Setup](#setup)
- [Quick Start](#quick-start)
- [Tutorial](#tutorial)
- [Examples](#examples)
- [Syntax](#syntax)
- [Standard Library](#standard-library)
- [CLI](#cli)
- [Package Manager](#package-manager)
- [Project Layout](#project-layout)
- [Troubleshooting](#troubleshooting)
- [Releases](#releases)

## Installation

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/XazepysK/SinceX/main/install.ps1 | iex
```

### Linux / Termux / Android (sh)

```sh
curl -fsSL https://raw.githubusercontent.com/XazepysK/SinceX/main/install.sh | sh
```

### What the installer does

- Detects OS + architecture.
- Downloads the matching raw binary from GitHub Release tag `bin`.
- Asks permission before install.
- Installs to PATH:
  - Windows: `%USERPROFILE%\.sincex\bin\sx.exe`
  - Linux/Android: `~/.local/bin/sx`
  - Termux: `$PREFIX/bin/sx`
- Asks to run `sx setup` for dependency install/check (permission-gated).

No zip/tar dependency.

### Manual install

Download the matching binary from Releases (`bin`) and place it on PATH.

Windows:
```powershell
mkdir "$env:USERPROFILE\.sincex\bin" -Force
# copy sx.exe there, then add to user PATH
```

Linux / Termux / Android:
```sh
mkdir -p ~/.local/bin
cp sx ~/.local/bin/sx
chmod +x ~/.local/bin/sx
export PATH="$HOME/.local/bin:$PATH"
```

## Setup

```sh
sx setup
sx setup --yes   # non-interactive
```

`setup`:
- copies/installs `sx` into your user PATH location
- checks for compiler toolchain (`clang`/`gcc`)
- can install missing toolchain dependencies after confirmation

Toolchain needed for `sx build` (native output). `sx run/check/ir` do not need a C compiler.

## Quick Start

Create `hello.sx`:

```sx
fun main() {
    Println("hello from sincex")
}
```

Run:

```sh
sx run hello.sx
```

Check:

```sh
sx check hello.sx
```

Build native executable:

```sh
sx build hello.sx -o hello
./hello
```

On Windows:

```powershell
sx build hello.sx -o hello.exe
.\hello.exe
```

Emit LLVM IR:

```sh
sx ir hello.sx
```

One-liner:

```sh
sx run -e 'Println("hi")'
```

Read source from stdin:

```sh
cat hello.sx | sx run --stdin
```

## Tutorial

### 1. Variables

```sx
fun main() {
    let x = 5
    mut y := 10
    set y = y + 1
    set y += 1
    Println(x, y)
}
```

- `let` binds a name.
- `mut` / `:=` declares mutable-style binding.
- `set` reassigns. Compound assignment: `+= -= *= /= %=`.

### 2. Types and literals

```sx
fun main() {
    let i = 42          # Int
    let b = 0b1010      # Int (binary)
    let o = 0o77        # Int (octal)
    let h = 0xFF        # Int (hex)
    let n = 1_000_000   # Int separator
    let f = 3.14        # Float
    let ok = true       # Bool
    let s = "hello"     # String
    let xs = [1, 2, 3]  # Array
    Println(i, b, o, h, n, f, ok, s, len(xs))
}
```

### 3. Control flow

```sx
fun main() {
    let n = 3

    if n > 2 {
        Println("big")
    } elif n == 2 {
        Println("two")
    } else {
        Println("small")
    }

    mut i = 0
    while i < 3 {
        Println(i)
        set i = i + 1
    }

    for j in 0..3 { Println(j) }    # 0,1,2
    for j in 0..=3 { Println(j) }   # 0,1,2,3

    let xs = [10, 20]
    for v in xs { Println(v) }

    loop {
        Println("once")
        break
    }
}
```

`break` / `continue` work in loops.

### 4. Functions

```sx
fun add(a: Int, b: Int) -> Int {
    ret a + b
}

pub fun twice(x: Int) -> Int {
    return add(x, x)
}

fn shout(msg) {           # fn alias, untyped param defaults Int
    Println(msg)
}

fun main() {
    Println(add(2, 3))
    Println(twice(21))
}
```

- `fun` / `fn` define functions.
- `ret` / `return` return values.
- `pub` / `export` marks exported symbol.

### 5. Structs and arrays

```sx
struct Point { x: Int, y: Int }

fun manhattan(p: Point) -> Int {
    return p.x + p.y
}

fun main() {
    let p = Point { x: 3, y: 4 }
    Println(manhattan(p))

    mut xs = [1, 2]
    push(xs, 3)
    Println(xs[0])
    Println(len(xs))
    Println(pop(xs))
    set xs[0] = 9
    Println(xs)
}
```

### 6. Imports / modules

`math.sx`:
```sx
fun helper(x: Int) -> Int { ret x + 1 }      # private helper
pub fun run(x: Int) -> Int { ret helper(x) } # exported
```

`main.sx`:
```sx
from "math.sx" use {run}

fun main() {
    Println(run(1))
}
```

Supported forms:
```sx
use "math.sx"
use {add, twice} from "math.sx"
from "math.sx" use add, twice
import "math.sx"
import * from "math.sx"
import {add as plus} from "math.sx"
```

Import rule:
- Named import selects exported symbols.
- Private (non-`pub`) helpers in the same imported module are included automatically so exported functions can call them.

### 7. Package manager

Manifest (`sx.json`):
```json
{
  "name": "my-lib",
  "version": "0.1.0",
  "main": "src/lib.sx",
  "requires": {
    "mathlib": "https://example.com/mathlib/sx.json"
  }
}
```

Dependencies (`requires.json`):
```json
{
  "mathlib": "https://example.com/mathlib/sx.json",
  "localdep": "../localdep/sx.json",
  "onefile": "https://example.com/util.sx"
}
```

Commands:
```sh
sx pkg init
sx pkg install
```

Defaults (changeable):
```sh
sx build app.sx --target-dir target
sx pkg install --modules-dir modules
```

Use installed package:
```sx
import * from "mathlib"
# or: from "mathlib" use {add}
```

## Examples

### Hello

```sx
fun main() {
    Println("hello from sincex")
}
```

### FizzBuzz-style loop

```sx
fun main() {
    for i in 1..=15 {
        if i % 3 == 0 {
            Println("fizz")
        } elif i % 5 == 0 {
            Println("buzz")
        } else {
            Println(i)
        }
    }
}
```

### Input + calculate

```sx
fun main() {
    let name = input("name: ")
    Println("hello", name)
}
```

### File I/O

```sx
fun main() {
    fs::write("note.txt", "hi")
    Println(fs::exists("note.txt"))
    Println(fs::readToString("note.txt"))
    fs::remove("note.txt")
}
```

### Path / env / process

```sx
fun main() {
    Println(os::cwd())
    Println(os::getEnv("HOME"))
    Println(path::join("a", "b.txt"))
    Println(path::baseName("/tmp/a.txt"))
    Println(process::run("echo hello"))
}
```

### HTTP server (JSX-native)

```sx
fun main() {
    let srv = http::createHttp(8080)
    Println("http://localhost:8080")

    loop {
        let c = http::accept(srv)
        if c < 0 { continue }

        let req = http::recv(c, 8192)
        let name = "SinceX"
        let page = <main class="app">
            <h1>Hello {name}</h1>
            <p>It works.</p>
        </main>
        http::respond(c, html::page(page, "SinceX"))
        http::close(c)
    }
}
```

Dev mode (restart on save):
```sh
sx dev site.sx
```

Custom response:

```sx
http::respond(c, "200 OK", "text/plain; charset=utf-8", "ok")
```

Full HTML page helper:

```sx
let body = "<main><h1>Home</h1></main>"
let page = html::page(body, "Home")
http::respond(c, "200 OK", "text/html; charset=utf-8", page)
```

Custom response:

```sx
http::respond(client, "200 OK", "text/plain; charset=utf-8", "hello")
```

### HTTP GET

```sx
fun main() {
    let body = http::get("https://example.com")
    Println(len(body))
}
```

### TCP client

```sx
fun main() {
    let fd = net::tcpConnect("127.0.0.1", 8080)
    net::tcpSend(fd, "ping")
    let reply = net::tcpRecv(fd, 1024)
    Println(reply)
    net::tcpClose(fd)
}
```

### SQLite (CLI-backed)

```sx
fun main() {
    db::sqliteExec("app.db", "create table if not exists t(id int);")
    db::sqliteExec("app.db", "insert into t values(1);")
    Println(db::sqliteQuery("app.db", "select * from t;"))
}
```

Requires `sqlite3` CLI available on system.

## Syntax

```text
Entry
  fun main() { ... }

Comments / directives
  # comment
  // comment
  #exclude(dcode) | #deny(unused) | #allow(unused)
  #warn(off) | #warn(on) | #warn(error)

Declarations
  let name = expr
  mut name := expr
  set name = expr
  set name += expr        # also -= *= /= %=
  fun name(a: Int) -> Int { ret expr }
  fn name(a, b) { ... }
  pub fun name(...) { ... }
  struct Name { field: Type, ... }

Literals / types
  Int      1  0b1010  0o77  0xFF  1_000
  Float    3.14
  Bool     true false
  String   "hello"
  Array    [1, 2, 3]

Control flow
  if cond { } elif cond { } else { }
  while cond { }
  loop { break }
  for i in 0..n { }       # exclusive
  for i in 0..=n { }      # inclusive
  for v in xs { }         # array
  break
  continue
  return expr / ret expr

Imports
  use "file.sx"
  use {a, b} from "file.sx"
  from "file.sx" use a, b
  import "file.sx"
  import * from "file.sx"
  import {a as alias} from "file.sx"

Operators
  + - * / %
  == != < > <= >=
  and or not
  = := += -= *= /= %=
  -> .. ..= :: .
```

## Standard Library

Core builtins:
```text
Println Print Printf len push pop append panic assert str type input
```

Filesystem / IO:
```text
fs::readToString(path)
fs::write(path, text)
fs::exists(path)
fs::remove(path)
fs::mkdir(path)
fs::createDirAll(path)
fs::readDir(path)

io::readToString(path)
io::write(path, text)
```

OS / env / process:
```text
os::getEnv(key) / env::var(key)
os::cwd() / env::cwd()
os::run(cmd) / process::run(cmd)
os::capture(cmd) / process::captureOutput(cmd)
```

Path / time:
```text
path::join(a, b)
path::baseName(path)
path::dirName(path)
path::ext(path)
time::nowMs()
```

HTTP / network:
```text
http::get(url)
http::post(url, body [, contentType])
http::put(url, body [, contentType])
http::delete(url [, body [, contentType]])
http::request(method, url [, body [, contentType]])

http::createHttp(port) / http::createHttp(host, port)
http::listen(port)
http::accept(serverFd)
http::recv(fd, maxBytes)
http::send(fd, data)
http::respond(fd, body)
http::respond(fd, status, contentType, body)
http::close(fd)

net::httpGet(url)
net::tcpConnect(host, port)
net::tcpSend(fd, data)
net::tcpRecv(fd, maxBytes)
net::tcpClose(fd)
```

SQL (CLI-backed):
```text
db::sqliteExec(dbPath, sql) / sql::exec(dbPath, sql)
db::sqliteQuery(dbPath, sql) / sql::query(dbPath, sql)
```

Note: native `sx build` supports a core subset of stdlib calls; unsupported stdlib calls report a clear interpreter-only diagnostic (run with `sx run`).

## CLI

```text
sx run <file.sx>                 Run source
sx dev <file.sx>                 Dev mode: rerun on file change
sx build <file.sx> [-o out]      Build native executable
sx ir <file.sx>                  Emit LLVM IR
sx check <file.sx>               Parse/import/strict checks
sx check-json <file.sx>          Machine-readable check
sx setup [--yes]                 Install sx to PATH + check/install compiler deps
sx pkg init [dir]                Create sx.json + requires.json
sx pkg install [dir]             Install requires into modules/
sx repl                          Interactive REPL

-e, --eval <code>                Run one-liner
--stdin                          Read source from stdin
-o, --out <path>                 Output path
--target-dir <path>              Build output dir (default: target)
--modules-dir <path>             Package/import dir (default: modules)
-O0..-O3 / --opt=N               Optimization level
--strict / -Wunused              Unused vars = error
-Wno-unused                      Allow unused vars
-q, --quiet / --warn=off         Hide warnings
-Werror / --warn=error           Warnings as errors
--warn=all                       Show warnings
--color=auto|always|never        Color control
--no-logo                        Hide logo
--no-ll / --keep-ll              Delete/keep generated .ll
--time                           Print elapsed time
-y, --yes                        Auto-confirm dependency installs
--debug / --trace                Statement trace
-v, --version / -h, --help
```

### CLI cookbook

```sh
# run
sx run hello.sx

# eval
sx run -e 'Println(2 + 2)'

# stdin
cat hello.sx | sx run --stdin

# check
sx check hello.sx
sx check-json hello.sx

# build (default output: target/<name>)
sx build hello.sx
sx build hello.sx --target-dir out
sx build hello.sx -o hello

# build optimization
sx build hello.sx -O2

# warnings/strict
sx run hello.sx --strict
sx run hello.sx --warn=error
sx run hello.sx --quiet

# modules dir for pkg/import
sx pkg install --modules-dir modules
sx run main.sx --modules-dir modules
```

## Package Manager

Files:
- `sx.json` — package manifest (`name`, `version`, `main`, optional `requires`)
- `requires.json` — dependency map

Dependency value can be:
- local `.sx` path
- local `sx.json` path
- remote `.sx` URL
- remote manifest URL (`sx.json`)

Behavior:
- `sx pkg install` creates `modules/` (or `--modules-dir`).
- URL deps ask permission before network fetch.
- If fetch tool missing, installer prompts to install `curl/wget` (OS package manager) where supported.
- Import resolver checks local path, then modules dir (upward), then package manifest `main`.

## Project Layout

```text
.
├─ hello.sx
├─ sx.json            # optional package manifest
├─ requires.json      # optional deps
├─ modules/           # installed deps (default)
└─ target/            # build output (default)
```

## Troubleshooting

- `sx build` fails with no `main()`: add `fun main() { ... }` (use `sx check` for modules).
- Native build says stdlib call is interpreter-only: run with `sx run`.
- `sx setup` can’t find/install compiler: install `clang`/`gcc` manually, rerun `sx setup`.
- Package URL install fails: check network/tool (`curl`/`wget`/PowerShell), rerun `sx pkg install`.
- `permission denied` on Linux/Termux: `chmod +x sx` or reinstall via installer.
- SQLite calls fail: install `sqlite3` CLI.

## Releases

- GitHub Release tag: `bin`
- Assets: raw binaries `sincex-<os>-<arch>[.exe]` and VSIX package
- Main repo contains installers/docs/examples (`install.ps1`, `install.sh`, README, examples)

## Notes

- `sx build` needs a `main()` entrypoint. Use `sx check` for modules.
- `http::get` and package URL fetch use platform network tools (PowerShell/curl/wget depending on OS).
- Package URL fetch asks permission before network download and can prompt to install missing `curl`/`wget`.
- Stdlib names use camelCase (`readToString`, `nowMs`, `baseName`); snake_case aliases are accepted for compatibility.
