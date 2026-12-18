# SinceX

Small language. Binary releases.

## Installation

Windows (PowerShell):
```powershell
irm https://raw.githubusercontent.com/XazepysK/SinceX/main/install.ps1 | iex
```

Linux / Termux / Android (sh):
```sh
curl -fsSL https://raw.githubusercontent.com/XazepysK/SinceX/main/install.sh | sh
```

Installer:
- detects OS + arch
- downloads matching raw binary from GitHub Release tag `bin`
- asks permission before install
- installs to PATH (`~/.local/bin`, Termux `$PREFIX/bin`, Windows `%USERPROFILE%\.sincex\bin`)
- asks to run `sx setup` for dependency install/check (permission-gated)

Manual setup:
```sh
sx setup
sx setup --yes   # non-interactive
```

## Tutorial

1. Install (command above).
2. Create `hello.sx`:
```sx
fun main() {
    Println("hello from sincex")
}
```
3. Run:
```sh
sx run hello.sx
```
4. Build native executable (needs compiler toolchain; `sx setup` can install/check it):
```sh
sx build hello.sx -o hello
./hello
```
5. Check without running:
```sh
sx check hello.sx
```

## Examples

Hello:
```sx
fun main() {
    Println("hello from sincex")
}
```

Variables / control flow:
```sx
fun main() {
    let x = 5
    mut y := 10
    set y += 1

    if y > x { Println("big") } else { Println("small") }

    for i in 0..3 { Println(i) }      # 0,1,2
    for i in 0..=3 { Println(i) }     # 0,1,2,3
}
```

Functions / arrays:
```sx
fun add(a: Int, b: Int) -> Int {
    ret a + b
}

fun main() {
    let xs = [1, 2, 3]
    Println(add(2, 3))
    Println(len(xs))
}
```

Struct:
```sx
struct Point { x: Int, y: Int }

fun manhattan(p: Point) -> Int {
    return p.x + p.y
}

fun main() {
    let p = Point { x: 3, y: 4 }
    Println(manhattan(p))
}
```

Import / module:
```sx
# math.sx
pub fun add(a: Int, b: Int) -> Int { ret a + b }
pub fun twice(x: Int) -> Int { ret add(x, x) }
```
```sx
# main.sx
import {add, twice} from "math.sx"
# also: use "math.sx"
# also: import * from "math.sx"
# also: import {add as plus} from "math.sx"

fun main() {
    Println(add(2, 3))
    Println(twice(21))
}
```

Stdlib (namespaced):
```sx
fun main() {
    fs::write("note.txt", "hi")
    Println(fs::exists("note.txt"))
    Println(fs::readToString("note.txt"))
    Println(path::join("a", "b.txt"))
    Println(os::cwd())
    Println(time::nowMs())
    fs::remove("note.txt")
}
```

## Syntax

```text
Entry
  fun main() { ... }

Comments / directives
  # comment
  // comment
  #deny(unused)  #allow(unused)  #warn(off)  #warn(error)

Declarations
  let name = expr
  mut name := expr
  set name = expr
  set name += expr        # also -= *= /= %=
  fun name(a: Int) -> Int { ret expr }
  fn name(a, b) { ... }   # fn alias; untyped param defaults Int
  pub fun ...             # export
  struct Name { x: Int, y: Int }

Types / literals
  Int      1  0b1010  0o77  0xFF  1_000
  Float    3.14
  Bool     true false
  String   "hi"
  Array    [1, 2, 3]

Control flow
  if cond { } elif cond { } else { }
  while cond { }
  loop { break }
  for i in 0..n { }       # exclusive
  for i in 0..=n { }      # inclusive
  for v in xs { }         # array
  break / continue
  return expr / ret expr

Imports
  use "file.sx"
  use {a, b} from "file.sx"
  from "file.sx" use a, b
  import "file.sx"
  import * from "file.sx"
  import {a as alias} from "file.sx"

Operators
  + - * / %  == != < > <= >=
  and or not
  = := += -= *= /= %=  ->  .. ..=  :: .

Builtins
  Println Print Printf len push pop append panic assert str type input

Stdlib (interpreter; some native codegen)
  fs::readToString fs::write fs::exists fs::remove fs::mkdir fs::createDirAll fs::readDir
  io::readToString io::write
  os::getEnv os::cwd os::run os::capture
  env::var env::cwd
  path::join path::baseName path::dirName path::ext
  time::nowMs
  process::run process::captureOutput
  http::get net::httpGet
  net::tcpConnect net::tcpSend net::tcpRecv net::tcpClose
  db::sqliteExec db::sqliteQuery sql::exec sql::query
```

## CLI

```text
sx run <file.sx>              run
sx build <file.sx> [-o out]   build native executable
sx ir <file.sx>               emit LLVM IR
sx check <file.sx>            parse/import/strict checks
sx check-json <file.sx>       machine-readable check
sx setup [--yes]              install sx to PATH + check/install compiler deps
sx repl                       REPL

-e, --eval <code>             run one-liner
--stdin                       read source from stdin
-o, --out <path>              output path
-O0..-O3                      optimization
--strict / -Wunused           unused vars = error
-q / --quiet / --warn=off     hide warnings
-Werror / --warn=error        warnings as errors
--color=auto|always|never     color control
--time                        print elapsed time
--debug / --trace             trace
```
