#!/usr/bin/env python3
"""Build the LuatOS luadb script image for WebGate.

Requirements:
    pip install lupa

Optional environment variable:
    LUPA_DIR  directory containing a local lupa build (added to sys.path).

Outputs:
    build/script.bin    64 KiB luadb image ready for 0x279000
    build/manifest.json build metadata and SHA-256
"""
from pathlib import Path
import hashlib
import json
import os
import struct
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
BUILD = ROOT / "build"
LUA_SRC = ROOT / "src"
WEB_SRC = ROOT / "web"

lupa_dir = os.environ.get("LUPA_DIR")
if lupa_dir:
    sys.path.insert(0, lupa_dir)

try:
    from lupa.lua53 import LuaRuntime
except ImportError as exc:
    raise SystemExit(
        "lupa is required: pip install lupa "
        "(or set LUPA_DIR to a directory containing the lupa package)"
    ) from exc

html = WEB_SRC.joinpath("index.html").read_text(encoding="utf8")
assert "]==]" not in html, "web/index.html must not contain the Lua long-string terminator"
BUILD.mkdir(exist_ok=True)
(BUILD / "lua").mkdir(exist_ok=True)
(BUILD / "lua" / "web_ui.lua").write_text("return [==[\n" + html + "\n]==]\n", encoding="utf8")

lua = LuaRuntime(encoding=None, register_eval=False, register_builtins=False)
dump = lua.eval(b'function(s,n) return string.dump(assert(load(s,n,"t",{})),true) end')


# Lua 5.3 on this host emits 64-bit bytecode headers; EC718 firmware expects 32-bit size_t fields.
def convert(data, old, new):
    assert data[:12] == bytes.fromhex("1b4c7561530019930d0a1a0a")
    assert data[12:17] == bytes([4, old, 4, 8, 8]), data[12:17]
    out = bytearray(data[:34])
    out[13] = new
    pos = 34

    def take(n):
        nonlocal pos
        assert 0 <= n <= len(data) - pos
        out.extend(data[pos:pos + n])
        pos += n
        return data[pos - n:pos]

    def num():
        return int.from_bytes(take(4), "little")

    def text():
        nonlocal pos
        count = take(1)[0]
        if count == 255:
            count = int.from_bytes(data[pos:pos + old], "little")
            pos += old
            out.extend(count.to_bytes(new, "little"))
        if count:
            take(count - 1)

    def proto():
        text()
        take(11)
        take(num() * 4)
        for _ in range(num()):
            tag = take(1)[0]
            if tag in (4, 20):
                text()
            else:
                take({0: 0, 1: 1, 3: 8, 19: 8}[tag])
        take(num() * 2)
        for _ in range(num()):
            proto()
        assert (num(), num(), num()) == (0, 0, 0)

    proto()
    assert pos == len(data)
    return bytes(out)


def checksum(blob):
    return blob + struct.pack("<H", sum(blob) & 0xffff)


def header(name, size):
    return checksum(
        bytes.fromhex("01045aa55aa502")
        + bytes([len(name)])
        + name
        + b"\x03\x04"
        + struct.pack("<I", size)
        + b"\xfe\x02"
    )


def compile_file(path, name):
    source = path.read_bytes().replace(b"\r", b"")
    host = dump(source, name.encode())
    arm = convert(host, 8, 4)
    assert convert(arm, 4, 8) == host
    return arm


order = ["main", "web_server", "sms_store", "net_info", "web_ui"]
entries = []
sizes = {}
for name in order:
    source = BUILD / "lua" / "web_ui.lua" if name == "web_ui" else LUA_SRC / (name + ".lua")
    assert source.is_file(), source
    raw = compile_file(source, name)
    entries.append((name + ".luac", raw))
    sizes[name] = len(raw)

root_hdr = bytearray(b"\x01\x04\x5a\xa5\x5a\xa5\x02\x02\x02\x00\x03\x04\x18\x00\x00\x00\x04\x02")
root_hdr.extend(struct.pack("<H", len(entries) + 1))
root_hdr.extend(b"\xfe\x02")
root_hdr.extend(struct.pack("<H", sum(root_hdr) & 0xffff))
assert len(root_hdr) == 24

blob = bytearray(root_hdr)
for name, content in entries:
    blob.extend(header(name.encode("ascii"), len(content)))
    blob.extend(content)
blob.extend(header(b".airm2m_all_crc#.bin", 16))
blob.extend(hashlib.md5(blob).digest())
assert len(blob) < 384 * 1024, len(blob)

# The reference packer pads the luadb image; script region is 384 KiB.
capacity = 65536 if len(blob) <= 65536 else ((len(blob) + 4095) // 4096) * 4096
script = bytes(blob) + b"\x00" * (capacity - len(blob))
(BUILD / "script.bin").write_bytes(script)
(BUILD / "manifest.json").write_text(
    json.dumps(
        {
            "project": "WebGate",
            "version": "1.1.0",
            "files": sizes,
            "luadb_bytes": len(blob),
            "script_bin_bytes": len(script),
            "sha256": hashlib.sha256(script).hexdigest(),
            "html_bytes": len(html.encode("utf8")),
        },
        ensure_ascii=False,
        indent=2,
    ),
    encoding="utf8",
)
print("files", sizes)
print("html", len(html.encode("utf8")), "luadb", len(blob), "script.bin", len(script))
print("sha256", hashlib.sha256(script).hexdigest())
