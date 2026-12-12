param(
    [ValidateSet('status','capture','play','stop','scan')]
    [string] $Action = 'status'
)
$ErrorActionPreference = 'Stop'
$bridgeFolder = Join-Path $PSScriptRoot '.godot\rain_bridge'
$sessionFile = Join-Path $bridgeFolder 'session.txt'
if (-not (Test-Path -LiteralPath $sessionFile)) { throw 'Open this project in Godot with Rain Bridge enabled.' }
$editorSession = [IO.File]::ReadAllText($sessionFile).Trim()
if (-not $editorSession) { throw 'Rain Bridge is offline.' }
$requestId = [Guid]::NewGuid().ToString('N')
$requestFile = Join-Path $bridgeFolder 'request.txt'
$responseFile = Join-Path $bridgeFolder 'response.json'
[IO.File]::WriteAllText($requestFile, "$editorSession $requestId $Action", [Text.UTF8Encoding]::new($false))
$deadline = [DateTime]::UtcNow.AddSeconds(8)
do {
    Start-Sleep -Milliseconds 125
    if (Test-Path -LiteralPath $responseFile) {
        try {
            $reply = [IO.File]::ReadAllText($responseFile) | ConvertFrom-Json
        } catch { continue }
        if ($reply.id -eq $requestId -and $reply.session -eq $editorSession) {
            if ($reply.error) { throw $reply.error }
            $reply | ConvertTo-Json -Depth 6
            return
        }
    }
} while ([DateTime]::UtcNow -lt $deadline)
if ((Test-Path -LiteralPath $requestFile) -and [IO.File]::ReadAllText($requestFile).Contains($requestId)) {
    [IO.File]::Delete($requestFile)
}
throw 'No reply from this editor session. Check the Godot editor and Rain Bridge plugin.'
