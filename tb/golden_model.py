#!/usr/bin/env python3
"""Golden model PRESENT-80 dan CRC-32, sekaligus pembuat tb/golden_pkg.sv.

Jalankan dari folder proyek:  python tb/golden_model.py
Hanya perlu dijalankan ulang kalau isi pengujian ingin diubah.
"""
import pathlib
import random
import zlib

SBOX = [0xC, 5, 6, 0xB, 9, 0, 0xA, 0xD, 3, 0xE, 0xF, 8, 4, 7, 1, 2]
INV = [SBOX.index(i) for i in range(16)]
M64, M80 = (1 << 64) - 1, (1 << 80) - 1


def round_keys(key):
    ks = []
    for i in range(1, 33):
        ks.append(key >> 16)
        key = ((key << 61) | (key >> 19)) & M80
        key = (SBOX[key >> 76] << 76) | (key & ((1 << 76) - 1))
        key ^= i << 15
    return ks


def sub(s, box):
    return sum(box[(s >> (4 * i)) & 15] << (4 * i) for i in range(16))


def pos(i):
    return 63 if i == 63 else (16 * i) % 63


def encrypt(pt, key):
    ks, s = round_keys(key), pt
    for i in range(31):
        s = sub(s ^ ks[i], SBOX)
        s = sum(((s >> b) & 1) << pos(b) for b in range(64))
    return s ^ ks[31]


def decrypt(ct, key):
    ks, s = round_keys(key), ct ^ round_keys(key)[31]
    for i in range(30, -1, -1):
        s = sum(((s >> pos(b)) & 1) << b for b in range(64))
        s = sub(s, INV) ^ ks[i]
    return s


def frame(*parts):
    body = b"".join(parts)
    return body + zlib.crc32(body).to_bytes(4, "big")


def request(cmd, payload):
    return frame(bytes([0xA5, cmd]), payload)


def reply(status, payload=0):
    return frame(bytes([0x5A, status]), payload.to_bytes(8, "big"))


OFFICIAL = [
    (0, 0, 0x5579C1387B228445),
    (0, M80, 0xE72C46C0F5945049),
    (M64, 0, 0xA112FFC72F68417B),
    (M64, M80, 0x3333DCD3213210D2),
]
KEY = 0x00112233445566778899
DATA = b"KLMB=40%"      # data sensor: kelembapan 40%


def main():
    for p, k, c in OFFICIAL:
        assert encrypt(p, k) == c and decrypt(c, k) == p
    assert zlib.crc32(b"123456789") == 0xCBF43926

    rng = random.Random(2026)
    vec = list(OFFICIAL)
    while len(vec) < 204:
        p, k = rng.getrandbits(64), rng.getrandbits(80)
        vec.append((p, k, encrypt(p, k)))

    pt = int.from_bytes(DATA, "big")
    ct = encrypt(pt, KEY)
    kb, cb = KEY.to_bytes(10, "big"), ct.to_bytes(8, "big")
    bad = bytearray(request(1, DATA))
    bad[7] ^= 0x01        # satu bit terbalik: angka '4' menjadi '5'
    frames = {
        "REQ_KEY": request(3, kb), "REQ_ENC": request(1, DATA),
        "REQ_DEC": request(2, cb), "REQ_BAD": bytes(bad),
        "REQ_UNK": request(7, DATA), "REQ_KEYF": request(3, b"\xff" * 10),
        "REQ_ENC0": request(1, bytes(8)),
        "RSP_OK0": reply(0), "RSP_ENC": reply(0, ct), "RSP_DEC": reply(0, pt),
        "RSP_CRC": reply(0xE1), "RSP_CMD": reply(0xE2), "RSP_NOKEY": reply(0xE3),
        "RSP_ENC0": reply(0, OFFICIAL[1][2]),
    }
    out = ["// DIBUAT OTOMATIS oleh tb/golden_model.py, jangan diedit manual.",
           "package golden_pkg;", "",
           f"  localparam int N_VEC = {len(vec)};   // 4 test vector resmi + acak", "",
           "  // {plaintext, kunci, ciphertext}",
           "  function automatic logic [207:0] vec(input int i);", "    case (i)"]
    for i, (p, k, c) in enumerate(vec):
        tag = "default" if i == len(vec) - 1 else str(i)
        out.append(f"      {tag}: vec = {{64'h{p:016X}, 80'h{k:020X}, 64'h{c:016X}}};")
    out += ["    endcase", "  endfunction", "",
            f"  // Kunci {KEY:020X}, data \"{DATA.decode()}\", ciphertext {ct:016X}"]
    for n, b in frames.items():
        out.append(f"  localparam logic [{len(b) * 8 - 1}:0] {n:<9} = {len(b) * 8}'h{b.hex().upper()};")
    out += ["", "endpackage", ""]
    dst = pathlib.Path(__file__).resolve().parent.parent / "tb" / "golden_pkg.sv"
    dst.write_text("\n".join(out))
    print("4 test vector resmi PRESENT-80 dan nilai cek CRC-32: cocok")
    print(f"ciphertext '{DATA.decode()}' = {ct:016X}")
    print(f"{dst.name} ditulis: {len(vec)} vektor, {len(frames)} frame")


if __name__ == "__main__":
    main()
