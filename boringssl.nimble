packageName = "boringssl"
version = "0.0.18"
author = "Status Research & Development GmbH"
description = "Nim ffi bindings for boringssl"
license = "MIT"
# Install what the build needs, plus the Wycheproof vectors that nim-libp2p's
# tests read. The rest of BoringSSL has paths that are too long for Windows.
# Without `srcDir`, nimble adds all of `boringssl`, as it is named like the package.
srcDir = "."
installDirs = @[
  "boringssl_units", "boringssl/crypto", "boringssl/decrepit", "boringssl/gen",
  "boringssl/include", "boringssl/ssl", "boringssl/third_party/fiat",
  "boringssl/third_party/wycheproof_testvectors",
]
installFiles = @["boringssl.nim", "boringssl_types.nim", "boringssl/LICENSE"]

requires "nim >= 2.0.0"

import os, strutils, sequtils

var flags = getEnv("NIMFLAGS", "") # Extra flags for the compiler

task format, "Format nim code using nph":
  exec "nph ./. *.nim"

task test, "Run tests":
  var nimc = "nim c -d:fast --threads:on " & flags

  when defined(windows):
    nimc &= " -d:nimDebugDlOpen"

  exec nimc & " tests/test_all.nim"
  exec "./tests/test_all"

task test_no_asm, "Run tests without BoringSSL assembly":
  flags = flags & " -d:BORINGSSL_USE_ASM=false "
  testTask()

task test_zero_record_buffers, "Run tests with TLS record buffer zeroing":
  flags = flags & " -d:BORINGSSL_ZERO_RECORD_BUFFERS=true "
  testTask()

task test_release, "Run tests - release":
  flags = flags & " -d:release "
  testTask()
