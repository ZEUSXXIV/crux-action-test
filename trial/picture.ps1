param([string]$Name)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$b = [Windows.Forms.Screen]::PrimaryScreen.Bounds
$i = New-Object Drawing.Bitmap $b.Width, $b.Height
[Drawing.Graphics]::FromImage($i).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
New-Item -ItemType Directory -Force "$env:RUNNER_TEMP\pictures" | Out-Null
$i.Save("$env:RUNNER_TEMP\pictures\$Name.png")
