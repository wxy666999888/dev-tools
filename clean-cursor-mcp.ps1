<#
.SYNOPSIS
  清理 Cursor IDE 关闭后残留的 MCP server 僵尸 node 进程。

.DESCRIPTION
  Cursor 已知问题：关闭 Cursor 不会终止 MCP server 进程，
  长期累积可能堆积数十个 node.exe 占用 1-2GB 内存。

.PARAMETER DryRun
  仅列出将被清理的进程，不实际终止。

.PARAMETER Force
  实际终止残留的 MCP node 进程。

.PARAMETER KillCursor
  强制结束所有 Cursor 进程（慎用，可能导致未保存的对话丢失）。

.EXAMPLE
  powershell -File clean-cursor-mcp.ps1 -DryRun
  powershell -File clean-cursor-mcp.ps1 -Force
#>
param(
    [switch]$DryRun,
    [switch]$Force,
    [switch]$KillCursor
)

$ErrorActionPreference = "Stop"

function Get-McpNodeProcesses {
    Get-CimInstance Win32_Process -Filter "Name='node.exe'" |
      Where-Object { $_.CommandLine -like '*mcp*' -or $_.CommandLine -like '*cursor*' }
}

if ($KillCursor) {
    $cursor = Get-Process -Name "Cursor" -ErrorAction SilentlyContinue
    if ($cursor) {
        Write-Host "强制结束 $($cursor.Count) 个 Cursor 进程" -ForegroundColor Yellow
        $cursor | Stop-Process -Force
    }
}

$procs = Get-McpNodeProcesses
if (-not $procs) {
    Write-Host "未发现 MCP 残留进程" -ForegroundColor Green
    return
}

Write-Host "发现 $($procs.Count) 个 MCP/残留 node 进程：" -ForegroundColor Cyan
$procs | Format-Table ProcessId, @{N="内存MB";E={[math]::Round($_.WorkingSetSize/1MB,1)}}, CommandLine -AutoSize

if ($DryRun) {
    Write-Host "DryRun 模式，未实际终止" -ForegroundColor Yellow
    return
}

if ($Force) {
    foreach ($p in $procs) {
        try {
            Stop-Process -Id $p.ProcessId -Force -ErrorAction Stop
            Write-Host "已终止 PID $($p.ProcessId)" -ForegroundColor Green
        } catch {
            Write-Host "终止 PID $($p.ProcessId) 失败: $_" -ForegroundColor Red
        }
    }
}
