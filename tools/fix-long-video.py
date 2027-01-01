#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
# Repairs the index of a Canon MOV over 4 GB (macOS, Linux, Windows).
# Usage: python3 fix-long-video.py INPUT.MOV OUTPUT.MOV   (INPUT is only read)
# Does not correct the sound counters of recordings longer than 6 h 12 min;
# fix-long-video.ps1 and the camera itself do.
import struct, sys, os
src, dst = sys.argv[1:3]
G = 1 << 32
KNOWN = (b'moov', b'free', b'skip', b'wide', b'udta', b'uuid')
f = open(src, 'rb')
L = os.path.getsize(src)
tables = []

def rd(o, n):
    f.seek(o)
    return f.read(n)

def atoms(b):
    p = 0
    while p + 8 <= len(b):
        z = struct.unpack_from('>I', b, p)[0]
        if z < 8 or p + z > len(b):
            raise SystemExit('ERROR: bad atom')
        yield b[p+4:p+8], b[p+8:p+z]
        p += z

def conv(b, shift):
    out = b''
    for t, d in atoms(b):
        if t in (b'trak', b'mdia', b'minf', b'stbl'):
            d = conv(d, shift)
        elif t == b'stco':
            n = struct.unpack_from('>I', d, 4)[0]
            hi, prev, a = 0, 0, []
            for v in struct.unpack_from('>%dI' % n, d, 8):
                if v < prev:
                    hi += G
                prev = v
                a.append(hi + v)
            tables.append(a)
            t, d = b'co64', d[:8] + struct.pack('>%dQ' % n, *[v + shift for v in a])
        out += struct.pack('>I', len(d) + 8) + t + d
    return out

p, ftyp, moov, md = 0, b'', None, None
while p + 8 <= L:
    z, t = struct.unpack('>I4s', rd(p, 8))
    end = p + z
    if t == b'mdat':
        while end < L and rd(end + 4, 4) not in KNOWN:
            end += G
        end = min(end, L)
        md = (p + 8, end)
    elif t == b'ftyp':
        ftyp = rd(p, z)
    elif t == b'moov':
        moov = rd(p + 8, z - 8)
    print(t.decode(), p, end - p)
    if end <= p:
        raise SystemExit('ERROR: bad size')
    p = end
head = len(ftyp) + 8 + len(conv(moov, 0)) + 16
tables.clear()
new = conv(moov, head - md[0])
if not all(md[0] <= v < md[1] for a in tables for v in a):
    raise SystemExit('ERROR: offset outside data')
n = md[1] - md[0]
with open(dst, 'xb') as w:
    w.write(ftyp + struct.pack('>I', len(new) + 8) + b'moov' + new)
    w.write(struct.pack('>I4sQ', 1, b'mdat', n + 16))
    f.seek(md[0])
    left = n
    while left:
        b = f.read(min(left, 1 << 23))
        if not b:
            raise SystemExit('ERROR: short read')
        w.write(b)
        left -= len(b)
print('REPAIR_OK', os.path.getsize(dst), head + n)
