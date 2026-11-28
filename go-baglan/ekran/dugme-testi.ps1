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
$els = Elements $w
Log "--- UIA ogeleri ($($els.Count)):"
$els | ForEach-Object { Log ("  [{0}] '{1}' @({2},{3}) {4}x{5}" -f $_.Type, $_.Name, $_.X, $_.Y, $_.W, $_.H) }

$testler = @(
  @{ ad = '01-kimlik-kopyala';  desen = 'Kimli.i kopyala' },
  @{ ad = '02-parola-yenile';   desen = 'Parolay. yenile' },
  @{ ad = '03-parola-kopyala';  desen = 'Parolay. kopyala' },
  @{ ad = '04-parola-degistir'; desen = 'Parolay. De.i.tir' },
  @{ ad = '05-uc-nokta-menu';   desen = '^Ayarlar$'; ilk = $true },
  @{ ad = '06-ray-ana-sayfa';   desen = '^Ana sayfa$' },
  @{ ad = '07-ray-son-baglanti'; desen = '^Son ba.lant.lar$' },
  @{ ad = '08-ray-favoriler';   desen = '^Favoriler$' },
  @{ ad = '09-ray-ayarlar';     desen = '^Ayarlar$'; son = $true },
  @{ ad = '10-uygulamayi-kur';  desen = 'Uygulamay. kur' },
  @{ ad = '11-baglan';          desen = '^Ba.lan$'; id = $true },
  @{ ad = '12-baglan-ok-menu';  desen = 'More|Daha|Di.er'; id = $true }
)
foreach ($t in $testler) {
  Log "--- $($t.ad)"
  $w = StartUi
  if (-not $w) { continue }
  $once = Elements $w
  $hedefler = @($once | Where-Object { $_.Name -match $t.desen })
  if ($t.ilk) { $hedefler = @($hedefler | Sort-Object Y) }
  if ($t.son) { $hedefler = @($hedefler | Sort-Object Y -Descending) }
  $e = $hedefler | Select-Object -First 1
  if (-not $e) { Log "  ! oge bulunamadi ($($t.desen))"; Shot "$($t.ad)-bulunamadi"; continue }
  if ($t.id) {
    $alan = $once | Where-Object { $_.Type -match 'Edit' } | Select-Object -First 1
    if ($alan) { [W]::Click($alan.X, $alan.Y); Start-Sleep 1; [System.Windows.Forms.SendKeys]::SendWait('123456789'); Start-Sleep 1 }
    else { Log "  ! kimlik alani bulunamadi" }
  }
  Set-Clipboard -Value 'BOS'
  $pencereOnce = (UiWindows | Measure-Object).Count
  Log ("  tiklama: '{0}' @({1},{2})" -f $e.Name, $e.X, $e.Y)
  [W]::Click($e.X, $e.Y)
  Start-Sleep 5
  Shot $t.ad
  $sonra = Elements (UiWindows | Select-Object -First 1)
  $pano = Get-Clipboard -Raw
  Log "  pano: $pano"
  Log ("  pencereler: " + ((Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } | ForEach-Object { "$($_.ProcessName)/$($_.MainWindowTitle)" }) -join ' | '))
  $fark = Compare-Object ($once | ForEach-Object { $_.Name }) ($sonra | ForEach-Object { $_.Name }) | Select-Object -First 25
  Log ("  degisen ogeler: " + (($fark | ForEach-Object { "$($_.SideIndicator)$($_.InputObject)" }) -join ' ; '))
  [System.Windows.Forms.SendKeys]::SendWait('{ESC}')
  Start-Sleep 1
}
StopUi
Log "=== bitti"
