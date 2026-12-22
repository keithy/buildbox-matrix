version       = "0.1.0"
author        = "BuildBox"
description   = "a greeting, built"
license       = "GPL-3.0-or-later"

bin           = @["hello_nim"]

requires "nim >= 2.0.0"

task build, "build the binary":
  exec "nim c -d:release --nimcache:build -o:hello_nim hello_nim.nim"

task clean, "remove the build output":
  rmDir "build"
  rmFile "hello_nim"
