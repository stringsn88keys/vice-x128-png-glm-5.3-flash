param([string]$Prg = "calib.prg", [string]$Png = "test.png", [int]$WaitSec = 16)
$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot
Get-Process x128 -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 1
$p = Start-Process -FilePath "E:\Emu\GTK3VICE-3.10-win64\bin\x128.exe" -ArgumentList '-autostart', $Prg, '-remotemonitor', '-remotemonitoraddress', '127.0.0.1:6510' -PassThru
Start-Sleep -Seconds $WaitSec
try {
  $c = New-Object System.Net.Sockets.TcpClient
  $c.ReceiveTimeout = 3000; $c.SendTimeout = 3000
  $c.Connect('127.0.0.1', 6510)
  $s = $c.GetStream()
  Start-Sleep -Milliseconds 800
  $buf = New-Object byte[] 8192
  try { $n = $s.Read($buf, 0, 8192); "BANNER: " + [System.Text.Encoding]::ASCII.GetString($buf, 0, $n) } catch { "BANNER: (none)" }

  $w = New-Object System.IO.StreamWriter($s); $w.NewLine = "`n"; $w.AutoFlush = $true
  function ReadResp($s) { try { $n = $s.Read($buf, 0, 8192); return [System.Text.Encoding]::ASCII.GetString($buf, 0, $n) } catch { return "(timeout)" } }
  $shotFull = Join-Path $PSScriptRoot $Png
  $w.WriteLine("screenshot `"$shotFull`""); Start-Sleep -Milliseconds 1500
  "SHOT RESP: " + (ReadResp $s)
  $exists = Test-Path (Join-Path $PSScriptRoot $Png)
  "PNG EXISTS: $exists"
  $w.WriteLine("x"); Start-Sleep -Seconds 4
  if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
  $c.Close()
} catch {
  "MONITOR FAILED: $($_.Exception.Message)"
  if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
}
