# Always-on-top Pip-Boy green progress bars for long tasks. Drag to move (the spot is remembered), right-click to close.
# Shows (1) any logs\*.log next to this script changed in the last 2 minutes whose last "tested a/b" line gives a bar,
#       (2) any progress\*.txt next to this script containing one line:  label,done,total
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace W -Name U -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetWindowPos(System.IntPtr h, System.IntPtr a, int x, int y, int cx, int cy, uint f);'

$logs = Join-Path $PSScriptRoot 'logs'
$prog = Join-Path $PSScriptRoot 'progress'
New-Item -ItemType Directory -Force $prog | Out-Null
$form = New-Object Windows.Forms.Form
$form.FormBorderStyle = 'None'; $form.TopMost = $true; $form.ShowInTaskbar = $false
$form.Size = New-Object Drawing.Size(300, 46); $form.BackColor = [Drawing.Color]::Black
$form.Opacity = 1.0; $form.StartPosition = 'Manual'
$scr = [Windows.Forms.Screen]::AllScreens | Where-Object { -not $_.Primary } | Select-Object -First 1   # display 2 if present
if (-not $scr) { $scr = [Windows.Forms.Screen]::PrimaryScreen }
$wa = $scr.WorkingArea
$form.Location = New-Object Drawing.Point(($wa.Right - 310), ($wa.Top + 92))
$posFile = Join-Path $PSScriptRoot 'overlay_pos.txt'
if (Test-Path $posFile) { $xy = (Get-Content $posFile -TotalCount 1) -split ','; if ($xy.Count -eq 2) { $form.Location = New-Object Drawing.Point([int]$xy[0], [int]$xy[1]) } }
$label = New-Object Windows.Forms.Label
$label.Dock = 'Fill'; $label.ForeColor = [Drawing.Color]::FromArgb(20, 255, 23)
$label.Font = New-Object Drawing.Font('Consolas', 18, [Drawing.FontStyle]::Bold); $label.TextAlign = 'MiddleLeft'
$form.Controls.Add($label)
$script:drag = $null
$script:started = @{}
foreach ($c in @($form, $label)) {
    $c.Add_MouseDown({ param($s, $e) if ($e.Button -eq 'Right') { $form.Close() } else { $script:drag = $e.Location } })
    $c.Add_MouseMove({ param($s, $e) if ($script:drag -and $e.Button -eq 'Left') {
        $form.Location = New-Object Drawing.Point(($form.Left + $e.X - $script:drag.X), ($form.Top + $e.Y - $script:drag.Y)) } })
    $c.Add_MouseUp({ $script:drag = $null; "$($form.Left),$($form.Top)" | Set-Content $posFile })
}
function Bar($name, $done, $total) {
    if (-not $script:started.ContainsKey($name) -or $done -lt $script:started[$name].done) {
        $script:started[$name] = @{ t = Get-Date; done = $done } }
    $s = $script:started[$name]
    $pct = if ($total) { [int](100 * $done / $total) } else { 0 }
    $eta = ''
    $gained = $done - $s.done; $secs = ((Get-Date) - $s.t).TotalSeconds
    if ($gained -gt 0 -and $secs -gt 20 -and $done -lt $total) {
        $left = [int](($total - $done) * $secs / $gained / 60); $eta = " ~${left}m left" }
    "{0} {1}/{2} {3}%{4}`n[{5}]" -f $name, $done, $total, $pct, $eta, (('#' * [int]($pct / 5)).PadRight(20, '-'))
}
$tick = {
    # keep above every other window, including Claude, without stealing focus
    [void][W.U]::SetWindowPos($form.Handle, [IntPtr]::new(-1), 0, 0, 0, 0, 0x0053)
    $lines = @()
    Get-ChildItem $logs -Filter *.log -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -gt (Get-Date).AddMinutes(-2) } | ForEach-Object {
            $last = Get-Content $_.FullName -Tail 30 -ErrorAction SilentlyContinue | Select-String 'tested (\d+)/(\d+)' | Select-Object -Last 1
            if ($last) {
                $a = [int]$last.Matches[0].Groups[1].Value; $b = [int]$last.Matches[0].Groups[2].Value
                if ($a -lt $b) { $lines += Bar $_.BaseName $a $b } } }
    Get-ChildItem $prog -Filter *.txt -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -gt (Get-Date).AddMinutes(-30) } | ForEach-Object {
            $p = (Get-Content $_.FullName -TotalCount 1) -split ','
            if ($p.Count -ge 3 -and [int]$p[1] -lt [int]$p[2]) { $lines += Bar $p[0] ([int]$p[1]) ([int]$p[2]) } }
    if ($lines.Count -eq 0) { $label.Text = " progress: idle"; $form.Width = 340; $form.Height = 36; $form.Opacity = 1.0 }
    else { $label.Text = ($lines -join "`n"); $form.Width = 340; $form.Height = [Math]::Max(72, 72 * $lines.Count); $form.Opacity = 1.0 }
}
$timer = New-Object Windows.Forms.Timer; $timer.Interval = 1000; $timer.Add_Tick($tick)
& $tick; $timer.Start()
[void]$form.ShowDialog()
