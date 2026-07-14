# dev-tools

个人在日常开发中积累的 Windows 实用小脚本集合。

## 包含的脚本

| 文件 | 说明 |
|------|------|
| `clean-cursor-mcp.ps1` | 清理 Cursor IDE 关闭后残留的 MCP server 僵尸进程 |
| `qr-decode.py` | 用 OpenCV 解码图片中的二维码 |

## 用法示例

清理 Cursor 僵尸进程（先预览再执行）：

```powershell
powershell -File clean-cursor-mcp.ps1 -DryRun
powershell -File clean-cursor-mcp.ps1 -Force
```

解码二维码：

```bash
python qr-decode.py path/to/image.png
```

## 说明

`clean-cursor-mcp.ps1` 解决的是 Cursor 的一个已知问题：关闭 Cursor 不会自动结束 MCP server 进程，长期累积会占用大量内存。
