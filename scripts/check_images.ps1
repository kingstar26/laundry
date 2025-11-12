$dir = "assets\images\services"
Get-ChildItem -Path $dir -Filter *.jpg | ForEach-Object {
    $path = $_.FullName
    try {
        $fs = [System.IO.File]::OpenRead($path)
        $buffer = New-Object byte[] 8
        $fs.Read($buffer,0,8) | Out-Null
        $fs.Close()
        $hex = ($buffer | ForEach-Object { $_.ToString("X2") }) -join ' '
        Write-Output ($_.Name + ': ' + $hex)
    } catch {
        Write-Output ($_.Name + ': ERROR - ' + $_.Exception.Message)
    }
}