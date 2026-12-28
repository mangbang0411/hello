$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://127.0.0.1:8000/')
$listener.Start()
Write-Output "serving $root at http://127.0.0.1:8000/"
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $req = $ctx.Request
    $res = $ctx.Response
    $rel = [System.Uri]::UnescapeDataString($req.Url.LocalPath).TrimStart('/')
    if ([string]::IsNullOrEmpty($rel)) { $rel = 'lunch.html' }
    $full = Join-Path $root $rel
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
      $bytes = [System.Text.Encoding]::UTF8.GetBytes('404 Not Found')
      $res.StatusCode = 404
    }
    else {
      switch -Regex ([System.IO.Path]::GetExtension($full).ToLower()) {
        '\.html$' { $ct = 'text/html; charset=utf-8' }
        '\.txt$' { $ct = 'text/plain; charset=utf-8' }
        '\.jpe?g$' { $ct = 'image/jpeg' }
        '\.png$' { $ct = 'image/png' }
        '\.webp$' { $ct = 'image/webp' }
        default { $ct = 'application/octet-stream' }
      }
      $bytes = [System.IO.File]::ReadAllBytes($full)
      $res.StatusCode = 200
    }
    $res.Headers['Content-Type'] = $ct
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
  }
  catch {
    try { $ctx.Response.StatusCode = 500 } catch { }
  }
  finally {
    $ctx.Response.Close()
  }
}
