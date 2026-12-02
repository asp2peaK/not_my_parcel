# Пересадка встроенного pck из обычной win64-сборки в старый GodotSteam exe (шаблона здесь нет).
import struct, sys
def pck_of(d):
    ps = struct.unpack('<Q', d[-12:-4])[0]; off = len(d) - 12 - ps
    assert d[off:off+4] == b'GDPC'
    return off, d[off:off+ps]
def rebase(p, delta):
    p = bytearray(p)
    pos = 4 + 16 + 64
    n = struct.unpack('<I', p[pos:pos+4])[0]; pos += 4
    for _ in range(n):
        sl = struct.unpack('<I', p[pos:pos+4])[0]; pos += 4 + sl
        o, sz = struct.unpack('<QQ', p[pos:pos+16])
        p[pos:pos+8] = struct.pack('<Q', o + delta); pos += 16 + 16
    return bytes(p)
def sections(d):
    pe = struct.unpack('<I', d[0x3c:0x40])[0]
    nsec = struct.unpack('<H', d[pe+6:pe+8])[0]; opt = struct.unpack('<H', d[pe+20:pe+22])[0]
    st = pe + 24 + opt
    return [(st + 40*i, d[st+40*i:st+40*i+8].rstrip(b'\0')) for i in range(nsec)]
def splice(steam, src):
    soff, _ = pck_of(steam)
    doff, p = pck_of(src)
    out = bytearray(steam[:soff]) + rebase(p, soff - doff) + struct.pack('<Q', len(p)) + b'GDPC'
    for at, name in sections(steam):
        if name == b'pck':
            rp = struct.unpack('<I', out[at+20:at+24])[0]
            out[at+16:at+20] = struct.pack('<I', len(out) - rp)
    return bytes(out)
if __name__ == '__main__':
    steam = open(sys.argv[1], 'rb').read(); src = open(sys.argv[2], 'rb').read()
    open(sys.argv[3], 'wb').write(splice(steam, src))
