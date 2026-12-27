# Firmware

| 文件 | 说明 |
| :--- | :--- |
| `script.bin` | WebGate v1.1.0 编译后的 luadb 脚本镜像，64 KiB，写入地址 `0x279000`（相对 `ap_flash` 脚本区） |
| `manifest.json` | 构建信息、模块大小与 SHA-256 |

`script.bin` 适用于已刷入 **LuatOS V2058 103** 底层固件的 Air780EPM。

普通用户推荐使用官方 Luatools，直接导入 `src/` 下 5 个 Lua 文件烧录，详见 [docs/FLASHING.md](../docs/FLASHING.md)。不要整片擦除，不要覆盖 `0x3F2000..0x400000` 校准/平台区域。

当前 `script.bin` SHA-256：

```text
eb6fcf03bf95da07ff7760053046bba4c222712fb3b8ae22895e8d89c4c33fa3
```
