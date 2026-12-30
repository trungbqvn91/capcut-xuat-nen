<#
  Tự xuất video từ một dự án CapCut 5.9 trên Windows, CHẠY NỀN: gửi thẳng cú bấm tới cửa sổ CapCut, không dùng chuột, bàn phím thật.
    powershell -NoProfile -ExecutionPolicy Bypass -File mau-capcut-5.9.ps1 -Draft "TEN-1|TEN-2" [-OutDir <thư mục CapCut đang lưu>]
  Nhiều dự án cách nhau bằng dấu | (ký tự không thể có trong tên), xuất lần lượt. CapCut phải đang đóng.
  In MỘT dòng JSON cho mỗi dự án; mã thoát 0 là mọi file đã kiểm tra. Một dự án lỗi thì dừng cả loạt, để CapCut mở nguyên cho người xem.
  CapCut không cho biết tên từng dòng trong danh sách, nên lệnh ghi dự án cần xuất thành "vừa sửa gần nhất" để nó lên dòng đầu (có bản lưu
  root_meta_info.json.bak-xuat), mở dòng đầu, rồi đối chiếu file .locked CapCut tạo trong đúng thư mục dự án trước khi bấm Xuất.
  CapCut tự vẽ giao diện nên Windows không thấy tên nút: hộp thoại nhận ra bằng TÊN/LỚP cửa sổ, nút tính từ MÉP cửa sổ (đo ngày 30/12/2026).
  Gặp cửa sổ lạ thì dừng và chụp lại, không bấm bừa. Không bao giờ bấm "Cài đặt ngay" hay "Chia sẻ".
#>
param([Parameter(Mandatory = $true)][string]$Draft, [string]$OutDir = (Join-Path $env:USERPROFILE "Downloads"), [int]$TimeoutSec = 600, [string]$ShotDir = $env:TEMP)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Drawing; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public class CcWin { public IntPtr H; public string Title, Cls; public int X, Y, W, Ht; public uint Pid; }
public static class Cc {
  [StructLayout(LayoutKind.Sequential)] struct R { public int L, T, Rt, B; }
  [StructLayout(LayoutKind.Sequential)] struct P { public int X, Y; }
  delegate bool Cb(IntPtr h, IntPtr l);
  [DllImport("user32")] static extern bool EnumWindows(Cb c, IntPtr l);
  [DllImport("user32")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32")] static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32")] static extern bool ScreenToClient(IntPtr h, ref P p);
  [DllImport("user32")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  [DllImport("user32")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int ht, uint f);
  [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern uint GetDpiForWindow(IntPtr h);
  [DllImport("user32")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
  public static void Aware() { SetThreadDpiAwarenessContext(new IntPtr(-4)); }
  public static double Dpi(IntPtr h) { return GetDpiForWindow(h); }
  public static uint ForegroundPid() { uint p; GetWindowThreadProcessId(GetForegroundWindow(), out p); return p; }
  public static List<CcWin> List(uint[] pids) {
    Aware(); var ok = new HashSet<uint>(pids); var o = new List<CcWin>();
    EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p); R r; if (ok.Contains(p) && IsWindowVisible(h) && GetWindowRect(h, out r) && r.Rt - r.L > 20 && r.B - r.T > 20) {
      var t = new StringBuilder(300); GetWindowText(h, t, 300); var c = new StringBuilder(300); GetClassName(h, c, 300);
      o.Add(new CcWin { H = h, Title = t.ToString(), Cls = c.ToString(), X = r.L, Y = r.T, W = r.Rt - r.L, Ht = r.B - r.T, Pid = p }); } return true; }, IntPtr.Zero);
    return o; }
  static IntPtr LP(int x, int y) { return new IntPtr(((y & 0xFFFF) << 16) | (x & 0xFFFF)); }
  // phải rê chuột vào trước: bấm thẳng thì nút trên thanh tiêu đề không nhận
  public static void Click(IntPtr h, int x, int y, bool dbl) {
    Aware(); R r; GetWindowRect(h, out r); var p = new P { X = r.L + x, Y = r.T + y }; ScreenToClient(h, ref p);
    foreach (int d in new[] { -6, -3, 0 }) { PostMessage(h, 0x200, IntPtr.Zero, LP(p.X + d, p.Y)); Thread.Sleep(120); }
    PostMessage(h, 0x201, new IntPtr(1), LP(p.X, p.Y)); Thread.Sleep(dbl ? 50 : 150); PostMessage(h, 0x202, IntPtr.Zero, LP(p.X, p.Y));
    if (dbl) { Thread.Sleep(60); PostMessage(h, 0x203, new IntPtr(1), LP(p.X, p.Y)); Thread.Sleep(40); PostMessage(h, 0x202, IntPtr.Zero, LP(p.X, p.Y)); } }
  public static void Close(IntPtr h) { PostMessage(h, 0x10, IntPtr.Zero, IntPtr.Zero); }
  // xuống dưới cùng, không kích hoạt, không đổi vị trí và cỡ
  public static void Sink(IntPtr h) { SetWindowPos(h, new IntPtr(1), 0, 0, 0, 0, 0x13); }
  public static void Shot(CcWin w, string f) { Aware(); using (var b = new Bitmap(w.W, w.Ht)) { using (var g = Graphics.FromImage(b)) { var dc = g.GetHdc(); PrintWindow(w.H, dc, 2); g.ReleaseHdc(dc); } b.Save(f); } }
}
'@
[Cc]::Aware()

function Get-CcPids { [uint32[]]@(Get-Process CapCut, VEDetector -ErrorAction SilentlyContinue | ForEach-Object { $_.Id }) }
function Get-CcWindows {
  $ids = Get-CcPids; $script:ticks++
  if ($ids -contains [Cc]::ForegroundPid()) { $script:front++ }
  if ($ids.Count -eq 0) { return @() }
  $w = @([Cc]::List($ids)); foreach ($x in $w) { [Cc]::Sink($x.H) }; $w
}
function Write-Outcome($ok, $code, $message, $extra = @{}) {
  $o = [ordered]@{ ok = $ok; draft = $Draft; code = $code; message = $message; steps = $script:log; frontPercent = [int](100 * $script:front / [Math]::Max(1, $script:ticks)) }
  foreach ($k in $extra.Keys) { $o[$k] = $extra[$k] }
  $o | ConvertTo-Json -Compress -Depth 4
}
function Stop-Unknown($code, $message) {
  $files = @(); $i = 0
  foreach ($w in (Get-CcWindows)) { $f = Join-Path $ShotDir "capcut-dung-$PID-$i.png"; try { [Cc]::Shot($w, $f); $files += "$($w.Title) [$($w.Cls)] $($w.W)x$($w.Ht): $f" } catch {}; $i++ }
  Write-Outcome $false $code $message @{ windows = $files }   # để CapCut mở nguyên cho người xem
  exit 1
}
# Nút cách mép phải/dưới (hoặc trái/trên nếu dương) tính ở độ phóng đã đo
function Invoke-At($w, [double]$x, [double]$y, [switch]$Double) {
  $k = [Cc]::Dpi($w.H) / $MeasuredDpi
  $px = if ($x -lt 0) { $w.W + $x * $k } else { $x * $k }; $py = if ($y -lt 0) { $w.Ht + $y * $k } else { $y * $k }
  [Cc]::Click($w.H, [int]$px, [int]$py, [bool]$Double)
}
function Wait-Until($seconds, [scriptblock]$test) { $t = [Diagnostics.Stopwatch]::StartNew(); while ($t.Elapsed.TotalSeconds -lt $seconds) { $r = & $test; if ($r) { return $r }; Start-Sleep -Milliseconds 400 }; $null }
# Vị trí bấm [x, y] theo pixel ở $MeasuredDpi, số âm tính từ mép phải/dưới của cửa sổ; máy có độ phóng khác được tự nhân lại.
# Máy nào vẫn bấm lệch thì tạo capcut-export-pos.json cạnh script chỉ chứa mục cần đổi, vd {"exportButton":[-210,32]}
$MeasuredDpi = 120.0
$Pos = @{ firstProject = @(420, 424); exportButton = @(-195, 32); confirmExport = @(-165, -34); cancelExport = @(-65, -34) }
$posFile = Join-Path $PSScriptRoot "capcut-export-pos.json"
if (Test-Path -LiteralPath $posFile) { $o = Get-Content -LiteralPath $posFile -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($k in @($Pos.Keys)) { if ($o.$k) { $Pos[$k] = @($o.$k) } } }
$ExportTitle = "^(Xuất|Export)$"

# ---- kiểm tra trước khi mở: mọi tên phải đúng rồi mới bắt đầu ----
$script:front = 0; $script:ticks = 0; $script:log = @()
if (Get-CcPids) { Write-Outcome $false "CAPCUT_RUNNING" "CapCut đang mở. Hãy lưu và đóng CapCut rồi chạy lại."; exit 1 }
$exe = Get-ChildItem (Join-Path $env:LOCALAPPDATA "CapCut\Apps") -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match "^5\.9\." } | Select-Object -First 1
if (-not $exe) { Write-Outcome $false "CAPCUT_VERSION_UNSUPPORTED" "Cần CapCut 5.9 (vị trí nút chỉ đo trên bản này)."; exit 1 }
$registry = Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft\root_meta_info.json"
function Get-Store { @((Get-Content -LiteralPath $registry -Raw -Encoding UTF8 | ConvertFrom-Json).all_draft_store) }
$names = @($Draft -split "\|" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($n in $names) {
  $hits = @(Get-Store | Where-Object { $_.draft_name -eq $n })
  if ($hits.Count -eq 0) { Write-Outcome $false "DRAFT_NOT_FOUND" "CapCut không có dự án tên $n. Chưa xuất dự án nào."; exit 1 }
  if ($hits.Count -gt 1) { Write-Outcome $false "DRAFT_AMBIGUOUS" "Có $($hits.Count) dự án cùng tên $n. Đổi tên một cái rồi chạy lại. Chưa xuất dự án nào."; exit 1 }
}
# Chỉ thay đúng con số giờ sửa của một mục, giữ nguyên từng ký tự còn lại của danh sách dự án
function Set-DraftFirst($id) {
  $text = [IO.File]::ReadAllText($registry)
  $rx = [regex]('\{[^{}]*"draft_id":"' + [regex]::Escape($id) + '"[^{}]*\}')
  if ($rx.Matches($text).Count -ne 1) { return $false }
  $max = [double](Get-Store | ForEach-Object { [double]$_.tm_draft_modified } | Measure-Object -Maximum).Maximum
  $now = [Math]::Max([double][DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() * 1000, $max + 1000000)
  $new = $rx.Replace($text, [Text.RegularExpressions.MatchEvaluator]{ param($m) [regex]::Replace($m.Value, '"tm_draft_modified":\d+', '"tm_draft_modified":' + $now.ToString("F0")) })
  Copy-Item -LiteralPath $registry "$registry.bak-xuat" -Force
  [IO.File]::WriteAllText("$registry.tmp", $new, (New-Object Text.UTF8Encoding $false)); Move-Item -LiteralPath "$registry.tmp" $registry -Force
  $true
}

foreach ($Draft in $names) {
$script:front = 0; $script:ticks = 0; $script:log = @(); $script:quiet = 0
$entry = Get-Store | Where-Object { $_.draft_name -eq $Draft } | Select-Object -First 1
$folder = $entry.draft_fold_path
$draftFile = Join-Path $folder "draft_content.json"
$expected = [double]([regex]::Match([IO.File]::ReadAllText($draftFile), '"duration":(\d+),"extra_info"').Groups[1].Value) / 1e6
if ($expected -le 0) { $expected = [double]$entry.tm_duration / 1e6 }
if (-not (Set-DraftFirst $entry.draft_id)) { Write-Outcome $false "REGISTRY_UNREADABLE" "Không sửa được danh sách dự án của CapCut; chưa đụng gì."; exit 1 }
$started = Get-Date

# ---- mở CapCut, dẹp hộp thoại quen ----
Start-Process $exe.GetFiles("CapCut.exe")[0].FullName -WindowStyle Minimized
$home1 = Wait-Until 60 {
  $w = @(Get-CcWindows); $h = $w | Where-Object { $_.Cls -like "HomePage*" -and $_.W -gt 900 } | Select-Object -First 1
  $other = @($w | Where-Object { -not $h -or $_.H -ne $h.H })
  foreach ($x in $other) {
    if ($x.Title -match "^(Kiểm tra môi trường|Environment)") { $script:log += "xac nhan kiem tra may"; Invoke-At $x ($x.W / 2) -51 }
    elseif ($h -and $x.W -lt 700) { $script:log += "dong hop: $($x.Title) $($x.W)x$($x.Ht)"; [Cc]::Close($x.H) }
  }
  if ($other.Count) { $script:quiet = 0; Start-Sleep -Milliseconds 900 } elseif ($h) { $script:quiet++ }
  # quảng cáo hiện muộn vài giây sau màn hình chính
  if ($h -and $script:quiet -ge 12) { $h }
}
if (-not $home1) { Stop-Unknown "HOME_NOT_READY" "Không tới được màn hình chính, có hộp thoại lạ." }
$script:log += "man hinh chinh"

# ---- mở đúng dự án ----
$editor = $null
foreach ($try in 1..2) {
  Invoke-At $home1 $Pos.firstProject[0] $Pos.firstProject[1] -Double
  $editor = Wait-Until 25 { @(Get-CcWindows) | Where-Object { $_.Cls -notlike "HomePage*" -and $_.W -gt 1000 -and $_.Ht -gt 700 } | Select-Object -First 1 }
  if ($editor) { break }
}
if (-not $editor) { Stop-Unknown "EDITOR_NOT_OPEN" "Không mở được dự án." }
if (-not (Wait-Until 20 { $l = Get-Item -LiteralPath (Join-Path $folder ".locked") -Force -ErrorAction SilentlyContinue; $l -and $l.LastWriteTime -ge $started })) { Stop-Unknown "WRONG_DRAFT" "Không xác nhận được CapCut đã mở đúng dự án $Draft." }
$script:log += "da mo du an"
Start-Sleep -Seconds 3

# ---- mở hộp Xuất rồi bấm Xuất ----
$dialog = $null
foreach ($try in 1..3) {
  Invoke-At $editor $Pos.exportButton[0] $Pos.exportButton[1]
  $dialog = Wait-Until 6 { @(Get-CcWindows) | Where-Object { $_.Title -match $ExportTitle } | Select-Object -First 1 }
  if ($dialog) { break }
}
if (-not $dialog) { Stop-Unknown "EXPORT_DIALOG_MISSING" "Không mở được hộp Xuất." }
$script:log += "hop Xuat"
Start-Sleep -Seconds 1
$clicked = Get-Date
Invoke-At $dialog $Pos.confirmExport[0] $Pos.confirmExport[1]

$isDone = {
  $null = Get-CcWindows
  $f = Get-ChildItem -LiteralPath $OutDir -File -ErrorAction SilentlyContinue | Where-Object { $_.BaseName -like "$([WildcardPattern]::Escape($Draft))*" -and $_.Extension -match "^\.(mp4|mov)$" -and $_.LastWriteTime -ge $clicked } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($f) {
    $eap = $ErrorActionPreference; $ErrorActionPreference = "SilentlyContinue"
    $d = & ffprobe -v error -show_entries format=duration -of csv=p=0 $f.FullName 2>$null; $ErrorActionPreference = $eap
    # file đang ghi dở chưa có mục lục nên ffprobe không đọc được độ dài
    if ($d -and [Math]::Abs([double]::Parse($d, [Globalization.CultureInfo]::InvariantCulture) - $expected) -lt 1) { @{ file = $f.FullName; seconds = [double]::Parse($d, [Globalization.CultureInfo]::InvariantCulture) } }
  }
}
$done = Wait-Until $TimeoutSec $isDone
if (-not $done) { Stop-Unknown "EXPORT_NOT_FINISHED" "Hết giờ mà chưa thấy file đủ $([Math]::Round($expected,1)) giây trong $OutDir. Có thể CapCut đang lưu vào thư mục khác (dùng -OutDir) hoặc hỏi mua Pro." }
$script:log += "da co file"

# ---- đóng lại như cũ ----
Start-Sleep -Seconds 2
$d2 = @(Get-CcWindows) | Where-Object { $_.Title -match $ExportTitle } | Select-Object -First 1
if ($d2) { Invoke-At $d2 $Pos.cancelExport[0] $Pos.cancelExport[1]; Start-Sleep -Seconds 1 }
$closed = Wait-Until 40 { $w = @(Get-CcWindows); if (-not (Get-Process CapCut -ErrorAction SilentlyContinue)) { $true } else { foreach ($x in ($w | Where-Object { $_.W -gt 1000 -or $_.Cls -like "HomePage*" })) { [Cc]::Close($x.H) }; Start-Sleep -Seconds 1 } }
Write-Outcome $true "EXPORTED" "Đã xuất xong." @{ file = $done.file; seconds = $done.seconds; tookSec = [int]((Get-Date) - $started).TotalSeconds; capcutClosed = [bool]$closed }
if (-not $closed) { Write-Outcome $false "CLOSE_FAILED" "Đã xuất nhưng CapCut chưa đóng được; dừng loạt."; exit 1 }
}
exit 0
