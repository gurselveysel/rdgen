param([string]$Senaryo, [string]$Exe, [string]$Out)
# GO Baglan Windows dugme testi: her dugme icin uygulamayi yeniden baslatir,
# UIA ile dugmeyi bulur, gercek fare tiklamasi yapar, ekran goruntusu alir.
$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, uint d, IntPtr e);
  public static void Click(int x, int y) { SetCursorPos(x, y); System.Threading.Thread.Sleep(150); mouse_event(2,0,0,0,IntPtr.Zero); System.Threading.Thread.Sleep(80); mouse_event(4,0,0,0,IntPtr.Zero); }
}
"@
New-Item -ItemType Directory -Force $Out | Out-Null
$rapor = Join-Path $Out "rapor-$Senaryo.txt"
function Log($s) { $s | Tee-Object -FilePath $rapor -Append }
function Shot($name) {
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp); $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save((Join-Path $Out "$Senaryo-$name.png")); $g.Dispose(); $bmp.Dispose()
}
function UiWindows { Get-Process | Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -match 'GO ?Ba' } }
function StopUi {
  foreach ($p in UiWindows) { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
  if ($script:pid0) { Stop-Process -Id $script:pid0 -Force -ErrorAction SilentlyContinue }
  Start-Sleep 3
}
function StartUi {
  StopUi
  $p = Start-Process -FilePath $Exe -PassThru; $script:pid0 = $p.Id
  for ($i = 0; $i -lt 60; $i++) { Start-Sleep 1; $w = UiWindows | Select-Object -First 1; if ($w) { break } }
  Start-Sleep 25
  $w = UiWindows | Select-Object -First 1
  if (-not $w) { Log "  ! pencere bulunamadi"; return $null }
  [W]::ShowWindow($w.MainWindowHandle, 9) | Out-Null
  [W]::SetWindowPos($w.MainWindowHandle, [IntPtr]::Zero, 20, 10, 1180, 740, 0x40) | Out-Null
  [W]::SetForegroundWindow($w.MainWindowHandle) | Out-Null
  Start-Sleep 3
  return $w
}
function Elements($w) {
  $root = [System.Windows.Automation.AutomationElement]::FromHandle($w.MainWindowHandle)
  $all = $root.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition)
  $list = @()
  foreach ($e in $all) {
    try {
      $r = $e.Current.BoundingRectangle
      if ($r.Width -gt 0 -and $r.Height -gt 0) {
        $list += [pscustomobject]@{ Name = $e.Current.Name; Type = $e.Current.ControlType.ProgrammaticName; X = [int]($r.X + $r.Width / 2); Y = [int]($r.Y + $r.Height / 2); W = [int]$r.Width; H = [int]$r.Height }
      }
    } catch {}
  }
  return $list
}

Log "=== Senaryo: $Senaryo  Exe: $Exe"
Log ("Calisan GOBaglan surecleri: " + ((Get-Process GOBaglan -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Id):$($_.Path)" }) -join ', '))
Log ("Servis: " + ((Get-Service | Where-Object { $_.Name -match 'Bag|rustdesk' } | ForEach-Object { "$($_.Name)=$($_.Status)" }) -join ', '))

$w = StartUi
if (-not $w) { Shot "00-acilis"; exit 0 }
Shot "00-acilis"


$testler = @(
  @{ ad = '01-kimlik-kopyala';   x = 554; y = 220 },
  @{ ad = '02-parola-yenile';    x = 474; y = 279 },
  @{ ad = '03-parola-kopyala';   x = 514; y = 279 },
  @{ ad = '04-parola-degistir';  x = 554; y = 279 },
  @{ ad = '05-uc-nokta-menu';    x = 559; y = 152 },
  @{ ad = '06-ray-ana-sayfa';    x = 60;  y = 82 },
  @{ ad = '07-ray-cihazlar';     x = 60;  y = 143 },
  @{ ad = '08-ray-favoriler';    x = 60;  y = 206 },
  @{ ad = '09-ray-ayarlar';      x = 60;  y = 688 },
  @{ ad = '10-sekme-favoriler';  x = 177; y = 353 },
  @{ ad = '11-uygulamayi-kur';   x = 945; y = 713 },
  @{ ad = '12-baglan';           x = 794; y = 285; id = $true },
  @{ ad = '13-baglan-ok-menu';   x = 984; y = 284; id = $true }
)
foreach ($t in $testler) {
  Log "--- $($t.ad)"
  $w = StartUi
  if (-not $w) { continue }
  if ($t.id) { [W]::Click(820, 227); Start-Sleep 1; [System.Windows.Forms.SendKeys]::SendWait('123456789'); Start-Sleep 1 }
  Set-Clipboard -Value 'BOS'
  Shot "$($t.ad)-once"
  [W]::Click($t.x, $t.y)
  Start-Sleep 6
  Shot $t.ad
  Log "  pano: $(Get-Clipboard -Raw)"
  Log ("  pencereler: " + ((Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } | ForEach-Object { "$($_.ProcessName)/$($_.MainWindowTitle)" }) -join ' | '))
  [System.Windows.Forms.SendKeys]::SendWait('{ESC}')
  Start-Sleep 1
}
Log ("Kayit defteri: " + ((Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall' -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match 'Bag|rustdesk' -or (Get-ItemProperty $_.PSPath).DisplayName -match 'Bag' } | ForEach-Object { $q = Get-ItemProperty $_.PSPath; "$($_.PSChildName)=$($q.DisplayName) $($q.DisplayVersion) $($q.InstallLocation)" }) -join ' ; '))
StopUi
Log "=== bitti"
# surum: go-baglan-5
