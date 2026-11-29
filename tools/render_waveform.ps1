param(
    [string]$VcdPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'sim/spec_example.vcd'),
    [string]$OutputPath = (Join-Path (Split-Path -Parent $PSScriptRoot) 'sim/spec_example_waveform.png')
)

# Render the top-level signals from the Icarus VCD without an extra package.
Add-Type -AssemblyName System.Drawing
$names = @('clk', 'reset', 'debug_state', 'debug_pc', 'debug_instruction', 'debug_alu_result')
$ids = @{}
$events = @{}
foreach ($name in $names) { $events[$name] = [System.Collections.ArrayList]::new() }

$depth = 0
$inData = $false
$time = [long]0
$maxTime = [long]0
foreach ($line in [System.IO.File]::ReadLines((Resolve-Path -LiteralPath $VcdPath))) {
    if (-not $inData) {
        if ($line -match '^\$scope\s') { $depth++ }
        elseif ($line -match '^\$upscope\s') { $depth-- }
        elseif ($depth -eq 1 -and $line -match '^\$var\s+\S+\s+\d+\s+(\S+)\s+(\w+)') {
            if ($names -contains $Matches[2]) { $ids[$Matches[1]] = $Matches[2] }
        }
        elseif ($line -match '^\$enddefinitions') { $inData = $true }
        continue
    }

    if ($line -match '^#(\d+)') {
        $time = [long]$Matches[1]
        $maxTime = $time
    }
    elseif ($line -match '^b([01xXzZ]+)\s+(\S+)$') {
        $value = $Matches[1]
        $id = $Matches[2]
        if ($ids.ContainsKey($id)) {
            [void]$events[$ids[$id]].Add([pscustomobject]@{ Time = $time; Value = $value })
        }
    }
    elseif ($line -match '^([01xXzZ])(\S+)$') {
        $value = $Matches[1]
        $id = $Matches[2]
        if ($ids.ContainsKey($id)) {
            [void]$events[$ids[$id]].Add([pscustomobject]@{ Time = $time; Value = $value })
        }
    }
}

foreach ($name in $names) {
    if ($events[$name].Count -eq 0) { throw "No VCD events found for $name" }
}

function Format-Value([string]$name, [string]$bits) {
    if ($bits -match '[xXzZ]') { return 'X' }
    $number = [Convert]::ToInt32($bits, 2)
    switch ($name) {
        'debug_state' {
            $states = @('FETCH', 'DECODE', 'EXECUTE', 'MEMORY', 'WB', 'HALT')
            if ($number -lt $states.Count) { return $states[$number] }
            return [string]$number
        }
        'debug_pc' { return ('{0:X2}' -f $number) }
        'debug_instruction' { return ('{0:X4}' -f $number) }
        'debug_alu_result' { return ('{0:X4}' -f $number) }
        default { return [string]$number }
    }
}

$width = 1550
$height = 620
$left = 205
$right = 1490
$top = 115
$rowHeight = 76
$plotWidth = $right - $left
$bitmap = [System.Drawing.Bitmap]::new($width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.Clear([System.Drawing.Color]::White)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$font = [System.Drawing.Font]::new('Consolas', 11)
$smallFont = [System.Drawing.Font]::new('Consolas', 9)
$titleFont = [System.Drawing.Font]::new('Segoe UI', 17, [System.Drawing.FontStyle]::Bold)
$ink = [System.Drawing.Brushes]::Black
$gridPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(225, 230, 235), 1)
$tracePen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(20, 90, 155), 2)
$boxPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(70, 110, 150), 1)
$fill = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(225, 240, 251))

try {
    $graphics.DrawString('Specification example: MOVI, ADD, STORE, HALT', $titleFont, $ink, 25, 20)
    $graphics.DrawString('Time (ns)', $smallFont, $ink, 25, 78)
    for ($tick = 0; $tick -le $maxTime; $tick += 20000) {
        $x = [int]($left + $tick * $plotWidth / $maxTime)
        $graphics.DrawLine($gridPen, $x, 100, $x, 580)
        $graphics.DrawString(([string]($tick / 1000)), $smallFont, $ink, $x - 10, 78)
    }

    for ($row = 0; $row -lt $names.Count; $row++) {
        $name = $names[$row]
        $y = $top + $row * $rowHeight
        $graphics.DrawString($name, $font, $ink, 20, $y + 19)
        $series = $events[$name]
        for ($i = 0; $i -lt $series.Count; $i++) {
            $start = [long]$series[$i].Time
            $end = if ($i + 1 -lt $series.Count) { [long]$series[$i + 1].Time } else { $maxTime }
            if ($end -le $start) { continue }
            $x0 = [int]($left + $start * $plotWidth / $maxTime)
            $x1 = [int]($left + $end * $plotWidth / $maxTime)
            $value = Format-Value $name ([string]$series[$i].Value)
            if ($name -eq 'clk' -or $name -eq 'reset') {
                $level = if ($value -eq '1') { $y + 9 } else { $y + 45 }
                $graphics.DrawLine($tracePen, $x0, $level, $x1, $level)
                if ($i + 1 -lt $series.Count) {
                    $nextValue = Format-Value $name ([string]$series[$i + 1].Value)
                    $nextLevel = if ($nextValue -eq '1') { $y + 9 } else { $y + 45 }
                    $graphics.DrawLine($tracePen, $x1, $level, $x1, $nextLevel)
                }
            }
            else {
                $boxWidth = [Math]::Max(1, $x1 - $x0)
                $graphics.FillRectangle($fill, $x0, $y + 8, $boxWidth, 39)
                $graphics.DrawRectangle($boxPen, $x0, $y + 8, $boxWidth, 39)
                if ($boxWidth -gt 31) {
                    $graphics.DrawString($value, $smallFont, $ink, $x0 + 3, $y + 18)
                }
            }
        }
    }
    $graphics.DrawString('Source: sim/spec_example.vcd (Icarus Verilog, 10 ns clock)', $smallFont, $ink, 20, 590)
    $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    Write-Output "Wrote $OutputPath"
}
finally {
    $fill.Dispose()
    $boxPen.Dispose()
    $tracePen.Dispose()
    $gridPen.Dispose()
    $titleFont.Dispose()
    $smallFont.Dispose()
    $font.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}
