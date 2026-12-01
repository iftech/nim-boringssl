# SPDX-License-Identifier: Apache-2.0 OR MIT
# Copyright (c) Status Research & Development GmbH

{.used.}

import std/[strutils, unittest]
import ../boringssl

suite "boringssl SipHash":
  test "SipHash-2-4 known answers":
    # BoringSSL crypto/siphash/siphash_tests.txt, with key/hash bytes decoded LE.
    const vectors = [
      ([0xC5D087C4224C175A'u64, 0x45D1100D571E16C1'u64], "", 0x05FFE78A6DA7069F'u64),
      ([0x3427E49A464567D5'u64, 0x01A13EC1E787ADC2'u64], "3c", 0x2F3620268ECD9896'u64),
      (
        [0x690E47748ABC1A3F'u64, 0x368C9D40BBE7AD7A'u64],
        "2a0d12d99b8c10",
        0x731E60BB2C994923'u64,
      ),
      (
        [0xB52D90B6407697AD'u64, 0x21E285DE5BC305FB'u64],
        "336ddbba25fc15fd",
        0x8C7F3B74C010A6C7'u64,
      ),
      (
        [0x975554E10C5FEB9E'u64, 0xF92D026E23CD3FC9'u64],
        "123569d0a53d5399cf",
        0xCE7429966F73257F'u64,
      ),
      (
        [0x70C3A97BDCC5E756'u64, 0x0CBEB6783B7D1195'u64],
        "d9a8402bc9303b5a67c3aa0f1975ac",
        0xFFE91559C532FCF5'u64,
      ),
      (
        [0x0A4CBB1DA30CCDFF'u64, 0x2F6E874A3DE8BC64'u64],
        "4c50fca688dcc34a62bf77554af22fca",
        0xFA5EB5C2FD6E269E'u64,
      ),
      (
        [0x2C10A0843DC80C49'u64, 0xD2333712F8113CD8'u64],
        "1f7312100fe65f082abecc08f276ff81164b21ad7ea83d7729dfd1ef622b5c39c884b3f82e49",
        0x2A009FAF41BB722B'u64,
      ),
      (
        [0x01C3E5811C98E181'u64, 0x72CCA1EE48B0A40C'u64],
        "012273854b89fb3c66e4427d460e8493927d71f44ba7ed7dc2b3cd3178faeb6f0471bc31436a85",
        0xAD151EBE5E48676D'u64,
      ),
      (
        [0x22A1E35A653E6662'u64, 0x116AF18211B169B8'u64],
        "82696187d910792ac92d50900677a1a0238d91cee3cd72ad949b50c53a0613add3bf0ab02c78e87f96847d5bda2bb31e4e19d92c933b1637aa00be18eec696",
        0x409268CB5353C0A2'u64,
      ),
      (
        [0x27AA1AFC77193F1D'u64, 0x6E732AE24DCB59F4'u64],
        "935e1cd9a08b1d0b57dbbc640915c6de3eec62f481cc64a27cda6a08db9e7dfa58d13dedad1ce2abfa967f059185b41f2b72114a4ba51a9a5d279f067ed9fba6",
        0xA1FF7D6BE80F4AF6'u64,
      ),
    ]
    for (key, messageHex, expected) in vectors:
      let message = parseHexStr(messageHex)
      checkpoint "message length " & $message.len
      let input =
        if message.len == 0:
          nil
        else:
          cast[ptr uint8](unsafeAddr message[0])
      check SIPHASH_24(key, input, csize_t(message.len)) == expected
