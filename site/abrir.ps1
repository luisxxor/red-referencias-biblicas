# Sirve esta carpeta en http://localhost:8765/ y abre el navegador.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File abrir.ps1   (Ctrl+C para detener)
param([int]$Port = 8765)
$root = [IO.Path]::GetFullPath($PSScriptRoot)
$l = New-Object Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Host "Red de Referencias en http://localhost:$Port/  (Ctrl+C para detener)"
Start-Process "http://localhost:$Port/"
$types = @{ '.html'='text/html; charset=utf-8'; '.json'='application/json; charset=utf-8' }
try {
  while ($l.IsListening) {
    $c = $l.GetContext()
    try {
      $p = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath.TrimStart('/'))
      if ($p -eq '') { $p = 'index.html' }
      $f = [IO.Path]::GetFullPath((Join-Path $root $p))
      if ($f.StartsWith($root) -and (Test-Path $f -PathType Leaf)) {
        $b = [IO.File]::ReadAllBytes($f)
        $e = [IO.Path]::GetExtension($f).ToLower()
        $c.Response.ContentType = $(if ($types[$e]) { $types[$e] } else { 'application/octet-stream' })
        $c.Response.ContentLength64 = $b.Length
        $c.Response.OutputStream.Write($b, 0, $b.Length)
      } else { $c.Response.StatusCode = 404 }
    } catch { } finally { $c.Response.Close() }
  }
} finally { $l.Stop() }
