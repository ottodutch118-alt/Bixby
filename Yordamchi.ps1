<#
 YORDAMCHI (PowerShell versiyasi) - Python kerak emas, Windows 10/11 da tayyor ishlaydi.

   och paint            -> Paint ochiladi          (ochib bo'lmasa Start menyudan qidiradi)
   yop paint            -> yopadi (avval odatdagidek, saqlashni so'rashi mumkin)
   majburan yop paint   -> saqlamasdan darhol yopadi
   ro'yxat              -> ochiq dasturlar
   Ovoz (o'zbekcha): tugma, F2 yoki Ctrl+Alt+Y -> brauzer oynasi ochiladi (Chrome va internet kerak)

 Ishga tushirish: Yordamchi.bat ni ikki marta bosing.
#>
param([switch]$Hidden, [switch]$NoGui)

# ===================== DASTURLAR RO'YXATI =====================
# names: shu nomlar bilan chaqirasiz | open: ochish buyrug'i | procs: yopiladigan jarayonlar
# Yangi dastur qo'shish: shu ro'yxatga yana bitta @{ ... } qator yozing.
$Apps = @(
  @{ names=@('paint','pent','peynt','paynt','пейнт','паинт','пэйнт'); open='mspaint'; procs=@('mspaint','PaintStudio.View') },
  @{ names=@('bloknot','notepad','блокнот'); open='notepad'; procs=@('notepad') },
  @{ names=@('kalkulyator','kalkulator','calculator','calc','калькулятор'); open='calc'; procs=@('calc','CalculatorApp','win32calc') },
  @{ names=@('chrome','google chrome','xrom','krom','хром','гугл хром'); open='chrome'; procs=@('chrome') },
  @{ names=@('edge','эдж','эдже'); open='msedge'; procs=@('msedge') },
  @{ names=@('firefox','фаерфокс','файрфокс'); open='firefox'; procs=@('firefox') },
  @{ names=@('word','vord','ворд'); open='winword'; procs=@('WINWORD') },
  @{ names=@('excel','eksel','эксель','ексель'); open='excel'; procs=@('EXCEL') },
  @{ names=@('powerpoint','pauerpoint','пауэрпоинт'); open='powerpnt'; procs=@('POWERPNT') },
  @{ names=@('vscode','code','vs code'); open='code'; procs=@('Code') },
  @{ names=@('pycharm','py charm','pay charm','paycharm','pychram','пайчарм','пичарм','пай чарм'); open='pycharm'; procs=@('pycharm64','pycharm') },
  @{ names=@('telegram','телеграм'); open='telegram'; procs=@('Telegram') },
  @{ names=@('papka','проводник','explorer'); open='explorer'; procs=@() }
)
# ==============================================================

# ===================== FAYL OCHISH SOZLAMALARI =====================
# "och yordamchi fayl" / "och html fayl" deganda shu papkalardan qidiriladi:
# Ish stoli, Hujjatlar, Yuklashlar, Rasmlar va shu skript turgan papka (ichkarida 4 darajagacha).
# Boshqa papka kerak bo'lsa qo'shing, masalan: $ExtraFolders = @('D:\Loyihalar', 'D:\Dars')
$ExtraFolders = @()
# Skript fayllari (.py, .bat, ...) ISHGA TUSHIRILMAYDI, shu dastur bilan matn sifatida ochiladi:
$ScriptEditor = 'notepad'      # xohlasangiz 'code' yoki PyCharm yo'lini yozing
$EditExt  = @('py','pyw','ps1','psm1','bat','cmd','js','vbs','sh')
# Bu turdagi fayllar xavfsizlik uchun umuman ochilmaydi (dastur ishga tushib ketmasligi uchun):
$BlockExt = @('exe','msi','scr','com','dll','reg','hta','wsf','wsh','vbe','jar','pif','lnk','url','cpl','msc','appref-ms','jse','msp','msu','application','gadget','scf','inf','ws','docm','xlsm','pptm','xlam')
# "och html fayl" -> eng yangi html fayl. Kengaytma so'zlari:
$ExtMap = @{
  'html'=@('html','htm'); 'htm'=@('htm','html'); 'py'=@('py'); 'txt'=@('txt'); 'pdf'=@('pdf');
  'docx'=@('docx','doc'); 'doc'=@('doc','docx'); 'word'=@('docx','doc'); 'xlsx'=@('xlsx','xls'); 'xls'=@('xls','xlsx');
  'excel'=@('xlsx','xls'); 'pptx'=@('pptx','ppt'); 'ppt'=@('ppt','pptx'); 'powerpoint'=@('pptx','ppt');
  'png'=@('png'); 'jpg'=@('jpg','jpeg'); 'jpeg'=@('jpeg','jpg'); 'rasm'=@('png','jpg','jpeg'); 'matn'=@('txt');
  'csv'=@('csv'); 'json'=@('json'); 'md'=@('md'); 'css'=@('css'); 'js'=@('js'); 'ps1'=@('ps1'); 'bat'=@('bat')
}
$FileWords = @('fayl','faylni','fayli','faylini','file','файл')
# ====================================================================

$OpenWords  = @('och','oching','ochib','ochi','ochgin','ochsin','ishga','open','run','start','launch','открой','открыть','запусти','запустить')
$CloseWords = @('yop','yoping','yopib','yopish','yopgin','yopsin','tugat','close','kill','закрой','закрыть')
$ForceWords = @('majburan','force','принудительно')
$ListWords  = @("ro'yxat",'royxat','list','список')
$HelpWords  = @('yordam','help','?','помощь')
$Fillers    = @('ber','iltimos','dastur','dasturni','dasturini','ilova','ilovani','menga','please','пожалуйста')

# Hech qachon yopilmaydigan jarayonlar (tizim va yordamchining o'zi)
$Protected = @('explorer','winlogon','csrss','wininit','services','lsass','svchost','dwm','smss','system',
  'registry','idle','powershell','pwsh','conhost','taskhostw','sihost','ctfmon','runtimebroker','searchhost',
  'startmenuexperiencehost','shellexperiencehost','textinputhost','fontdrvhost','audiodg','wscript','cscript')

$HelpText = @"
Buyruqlar:
  och <dastur>           masalan: och paint, och chrome, och telegram
  yop <dastur>           masalan: yop chrome
  majburan yop <dastur>  saqlamasdan darhol yopadi
  ro'yxat                ochiq dasturlar
Tanish nomlar: paint, bloknot, kalkulyator, chrome, edge, firefox, word, excel, powerpoint, vscode, pycharm, telegram, papka.
Boshqa dasturlar uchun Start menyudagi nomini yozing (masalan: och zoom).
Fayl ochish:           och yordamchi fayl   |   och html fayl (eng yangi html)   |   och index.html
                       (Ish stoli, Hujjatlar, Yuklashlar, Rasmlar va yordamchi papkasidan qidiradi;
                        .py/.bat kabi skriptlar ishga tushmaydi, matn sifatida ochiladi)
Ovoz: Gapirish tugmasi, F2 yoki Ctrl+Alt+Y - ovoz oynasi ochiladi, undagi 'Eshitish' tugmasini bosganingizdagina eshitadi (o'zbekcha, Chrome va internet kerak).
Hands-free: pastdagi 'Neo deb chaqirish' katakchasini belgilang. Keyin 'Neo' deysiz (signal chiqadi), so'ng buyruq: 'Neo, och paint'.
"@

# ---------------- Buyruqni tushunish ----------------
function Parse-Command([string]$text) {
  $t = $text.Trim().ToLower()
  foreach ($c in @(0x2019, 0x02BB, 0x2018, 0x0060, 0x02BC)) { $t = $t.Replace([string][char]$c, "'") }
  $words = @($t -split '\s+' | Where-Object { $_ })
  $r = @{ action = ''; name = ''; force = $false; file = $false }
  if ($words.Count -eq 0) { return $r }
  if ($HelpWords -contains $words[0]) { $r.action = 'help'; return $r }
  if ($ListWords -contains $words[0]) { $r.action = 'list'; return $r }
  $rest = @()
  foreach ($w in $words) {
    if ($ForceWords -contains $w) { $r.force = $true }
    elseif ((-not $r.action) -and ($OpenWords -contains $w)) { $r.action = 'open' }
    elseif ((-not $r.action) -and ($CloseWords -contains $w)) { $r.action = 'close' }
    elseif ($FileWords -contains $w) { $r.file = $true }
    elseif ($Fillers -contains $w) { }
    else { $rest += $w }
  }
  $r.name = ($rest -join ' ')
  if (-not $r.name) { $r.action = '' }
  return $r
}

function Find-App([string]$name) {
  $cands = @($name)
  foreach ($suf in @('ni','ga','dan')) {
    if ($name.EndsWith($suf) -and $name.Length -gt ($suf.Length + 1)) { $cands += $name.Substring(0, $name.Length - $suf.Length) }
  }
  foreach ($c in $cands) {
    foreach ($a in $Apps) { if ($a.names -contains $c) { return $a } }
  }
  return $null
}

function Find-Shortcut([string]$q) {
  if (-not $q) { return $null }
  $roots = @("$env:ProgramData\Microsoft\Windows\Start Menu\Programs", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs")
  $files = foreach ($r in $roots) {
    if (Test-Path $r) { Get-ChildItem -Path $r -Recurse -Filter '*.lnk' -ErrorAction SilentlyContinue }
  }
  $exact = $files | Where-Object { $_.BaseName.ToLower() -eq $q } | Select-Object -First 1
  if ($exact) { return $exact.FullName }
  $part = $files | Where-Object { $_.BaseName.ToLower().Contains($q) } | Sort-Object { $_.BaseName.Length } | Select-Object -First 1
  if ($part) { return $part.FullName }
  return $null
}

# ---------------- Fayl qidirish ----------------
function Get-SearchRoots {
  $r = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('MyDocuments'),
         "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Pictures")
  if ($PSScriptRoot) { $r += $PSScriptRoot }
  $r += $ExtraFolders
  return @($r | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | ForEach-Object { (Resolve-Path -LiteralPath $_).Path } | Select-Object -Unique)
}

function Get-AllFiles {
  $skip = '[\\/](node_modules|\.git|venv|\.venv|__pycache__|site-packages|AppData)[\\/]'
  foreach ($root in (Get-SearchRoots)) {
    Get-ChildItem -LiteralPath $root -File -Recurse -Depth 4 -ErrorAction SilentlyContinue |
      Where-Object { ($_.FullName -notmatch $skip) -and ($BlockExt -notcontains $_.Extension.TrimStart('.').ToLower()) }
  }
}

function Find-Files([string]$q) {
  $q = $q.Trim().ToLower()
  if (-not $q) { return @() }
  $files = @(Get-AllFiles | Sort-Object FullName -Unique)
  if ($files.Count -eq 0) { return @() }
  $m = @()
  # 1) Kengaytma so'zi: "html" -> eng yangi .html fayl
  if ($ExtMap.ContainsKey($q)) {
    $exts = $ExtMap[$q]
    $m = @($files | Where-Object { $exts -contains $_.Extension.TrimStart('.').ToLower() } | Sort-Object LastWriteTime -Descending)
    if ($m.Count -gt 0) { return $m }
  }
  # 2) To'liq nom: "index.html"
  if ($q.Contains('.')) {
    $m = @($files | Where-Object { $_.Name.ToLower() -eq $q } | Sort-Object LastWriteTime -Descending)
    if ($m.Count -gt 0) { return $m }
  }
  # 3) Nom bo'yicha: aniq > boshlanadi > ichida bor; tenglarida eng yangisi
  $scored = foreach ($f in $files) {
    $b = $f.BaseName.ToLower()
    $sc = if ($b -eq $q) { 0 } elseif ($b.StartsWith($q)) { 1 } elseif ($b.Contains($q)) { 2 } else { 99 }
    if ($sc -lt 99) { [pscustomobject]@{ f = $f; sc = $sc } }
  }
  $m = @($scored | Sort-Object -Property @{Expression='sc'}, @{Expression={$_.f.LastWriteTime}; Descending=$true} | ForEach-Object { $_.f })
  if ($m.Count -gt 0) { return $m }
  # 4) Ovoz noto'g'ri eshitilgan bo'lsa: o'xshash nom
  if ($q.Length -ge 5) {
    $lim = if ($q.Length -le 7) { 1 } else { 2 }
    $m = @($files | Select-Object -First 6000 | Where-Object { (Get-Lev $q $_.BaseName.ToLower()) -le $lim } | Sort-Object LastWriteTime -Descending)
  }
  return $m
}

function Open-File([string]$q, [bool]$quiet = $false) {
  if (-not $q) { return "✗ Qaysi faylni? Masalan: och yordamchi fayl" }
  $m = @(Find-Files $q)
  if ($m.Count -eq 0) {
    if ($quiet) { return $null }
    return "✗ '$q' nomli fayl topilmadi (qidiriladi: Ish stoli, Hujjatlar, Yuklashlar, Rasmlar, yordamchi papkasi)."
  }
  $f = $m[0]
  $ext = $f.Extension.TrimStart('.').ToLower()
  try {
    if ($EditExt -contains $ext) { Start-Process $ScriptEditor -ArgumentList ('"' + $f.FullName + '"') -ErrorAction Stop }
    else { Start-Process -FilePath $f.FullName -ErrorAction Stop }
  } catch { return "✗ Ochib bo'lmadi: $($_.Exception.Message)" }
  $msg = "✓ Ochildi: " + $f.FullName
  if ($m.Count -gt 1) {
    $o = @($m | Select-Object -Skip 1 -First 3 | ForEach-Object { $_.Name })
    $more = if ($m.Count -gt 4) { ', ...' } else { '' }
    $msg += "`nYana " + ($m.Count - 1) + " ta mos fayl bor: " + ($o -join ', ') + $more + "`nAniq ochish uchun to'liq nomini ayting: och <nom.kengaytma>"
  }
  return $msg
}

# ---------------- Ochish / yopish / ro'yxat ----------------
function Open-App([string]$name) {
  $app = Find-App $name
  if ($app) {
    try { Start-Process $app.open -ErrorAction Stop; return "✓ $name ochildi" } catch { }
  }
  # Start menyudagi yorliq: avval dasturning ochish nomi bilan (masalan pycharm), keyin aytilgan nom bilan
  $lnk = $null
  if ($app) { $lnk = Find-Shortcut $app.open }
  if (-not $lnk) { $lnk = Find-Shortcut $name }
  if ($lnk) {
    try { Start-Process $lnk -ErrorAction Stop; return "✓ $name ochildi" }
    catch { return "✗ Ochib bo'lmadi: $($_.Exception.Message)" }
  }
  if ($app) { return "✗ $name topilmadi (o'rnatilmagan bo'lishi mumkin). Start menyudagi aniq nomini yozib ko'ring." }
  # Dastur emas: shu nomli fayl bormi? (masalan: och html, och hisobot)
  $fr = Open-File $name $true
  if ($fr) { return $fr }
  try { Start-Process $name -ErrorAction Stop; return "✓ $name ochildi" }
  catch { return "✗ '$name' topilmadi. Dastur bo'lsa Start menyudagi nomini, fayl bo'lsa 'och <nom> fayl' deb yozing." }
}

function Get-MySession { return [System.Diagnostics.Process]::GetCurrentProcess().SessionId }

function Close-App([string]$name, [bool]$force) {
  $app = Find-App $name
  $sid = Get-MySession
  if ($app) {
    if ($app.procs.Count -eq 0) { return "✗ $name ni yopib bo'lmaydi" }
    $procs = @(Get-Process -Name $app.procs -ErrorAction SilentlyContinue | Where-Object { $_.SessionId -eq $sid })
  } else {
    $q = $name -replace '\.exe$', ''
    if ($q.Length -lt 3) { return "✗ Nomi juda qisqa: '$name'" }
    $procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
      $_.SessionId -eq $sid -and $_.MainWindowHandle -ne 0 -and $_.ProcessName.ToLower().Contains($q) })
  }
  $before = $procs.Count
  $procs = @($procs | Where-Object { $Protected -notcontains $_.ProcessName.ToLower() })
  if ($procs.Count -eq 0) {
    if ($before -gt 0) { return "✗ $name himoyalangan (tizim dasturi), yopilmaydi" }
    return "✗ '$name' ishlamayapti yoki topilmadi"
  }
  $pn = @($procs | ForEach-Object { $_.ProcessName } | Sort-Object -Unique)
  if ((-not $app) -and ($pn.Count -gt 1)) { return "Bir nechta mos dastur: " + ($pn -join ', ') + "`nAniqroq yozing." }
  foreach ($p in $procs) {
    try { if ($force) { $p.Kill() } else { [void]$p.CloseMainWindow() } } catch { }
  }
  if ($force) { Start-Sleep -Milliseconds 500 } else { Start-Sleep -Seconds 2 }
  $left = @($procs | Where-Object { try { $_.Refresh(); -not $_.HasExited } catch { $false } })
  if ($left.Count -gt 0) {
    return "… $name hali yopilmadi (saqlashni so'rayotgan bo'lishi mumkin).`nSaqlamasdan yopish: majburan yop $name"
  }
  return "✓ $name yopildi"
}

function List-Apps {
  $sid = Get-MySession
  $n = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
      $_.SessionId -eq $sid -and $_.MainWindowTitle -and ($Protected -notcontains $_.ProcessName.ToLower()) } |
    ForEach-Object { $_.ProcessName } | Sort-Object -Unique)
  if ($n.Count -eq 0) { return "Ochiq dastur yo'q" }
  return "Ochiq dasturlar: " + ($n -join ', ')
}

function Handle-Command([string]$text) {
  $p = Parse-Command $text
  switch ($p.action) {
    'help'  { return $HelpText }
    'list'  { return (List-Apps) }
    'open'  { if ($p.file) { return (Open-File $p.name) } else { return (Open-App $p.name) } }
    'close' {
      if ($p.file) { return "Fayl oynasini yopish qo'llanmaydi. Dastur nomini ayting (masalan: yop word)." }
      return (Close-App $p.name $p.force)
    }
    default { return "Tushunmadim. 'och paint' yoki 'yop chrome' deb yozing. 'yordam' - buyruqlar." }
  }
}

# ---------------- Ovoz sozlamasi ----------------
# Ovoz tanish Windows'ning o'z (oflayn) dvigateli bilan ishlaydi va faqat shu so'zlarni taniydi.
# O'zbekcha dvigatel Windows'da yo'q, shuning uchun rus yoki ingliz tili ishlatiladi.
$VoiceSets = @{
  'ru' = @{ verbs=@('открой','запусти','закрой'); example='открой пейнт  /  закрой хром'
            apps=@('пейнт','блокнот','калькулятор','хром','эдж','фаерфокс','ворд','эксель','пауэрпоинт','телеграм','проводник') }
  'en' = @{ verbs=@('open','launch','close'); example='open paint  /  close chrome'
            apps=@('paint','notepad','calculator','chrome','edge','firefox','word','excel','powerpoint','telegram') }
}

function Get-VoiceInfo {
  $script:VoiceDiag = ''
  try {
    Add-Type -AssemblyName System.Speech -ErrorAction Stop
    $list = @([System.Speech.Recognition.SpeechRecognitionEngine]::InstalledRecognizers())
    if ($list.Count -gt 0) {
      $script:VoiceDiag = 'Topilgan tillar: ' + (($list | ForEach-Object { $_.Culture.Name }) -join ', ') + '.'
    } else {
      $script:VoiceDiag = "Windows'da hech qanday ovoz tanish tili o'rnatilmagan."
    }
    foreach ($pref in @('ru','en')) {
      $rec = $list | Where-Object { $_.Culture.TwoLetterISOLanguageName -eq $pref } | Select-Object -First 1
      if ($rec) { return @{ culture = $rec.Culture.Name; set = $VoiceSets[$pref] } }
    }
  } catch { $script:VoiceDiag = 'Xato: ' + $_.Exception.Message }
  return $null
}
$VoiceFix = "Tuzatish: Sozlamalar > Vaqt va til > Til > English (United States) ni qo'shing > Parametrlar (Options) > 'Nutqni tanish' (Speech recognition) ni yuklab oling, keyin kompyuterni qayta yoqing."


$VoiceCode = @'
param($culture, $verbs, $apps)
Add-Type -AssemblyName System.Speech
$info = [System.Speech.Recognition.SpeechRecognitionEngine]::InstalledRecognizers() |
        Where-Object { $_.Culture.Name -eq $culture } | Select-Object -First 1
$e = New-Object System.Speech.Recognition.SpeechRecognitionEngine($info)
try {
  $gb = New-Object System.Speech.Recognition.GrammarBuilder
  $gb.Culture = $info.Culture
  $v = New-Object System.Speech.Recognition.Choices
  $v.Add([string[]]$verbs)
  $a = New-Object System.Speech.Recognition.Choices
  $a.Add([string[]]$apps)
  $gb.Append($v)
  $gb.Append($a)
  $e.LoadGrammar((New-Object System.Speech.Recognition.Grammar($gb)))
  $e.SetInputToDefaultAudioDevice()
  $r = $e.Recognize([TimeSpan]::FromSeconds(7))
  if ($r) {
    if ($r.Confidence -ge 0.6) { $r.Text } else { 'LOW:' + $r.Text }
  }
} catch {
  'ERR:' + $_.Exception.Message
} finally {
  $e.Dispose()
}
'@

# ---------------- Ovozdan chiqqan matnni tuzatish (noto'g'ri eshitilgan so'zlar) ----------------
function Get-Lev([string]$a, [string]$b) {
  $n = $a.Length; $m = $b.Length
  if ($n -eq 0) { return $m }
  if ($m -eq 0) { return $n }
  $prev = 0..$m
  for ($i = 1; $i -le $n; $i++) {
    $cur = New-Object int[] ($m + 1); $cur[0] = $i
    for ($j = 1; $j -le $m; $j++) {
      $cost = if ($a[$i-1] -eq $b[$j-1]) { 0 } else { 1 }
      $cur[$j] = [Math]::Min([Math]::Min($cur[$j-1] + 1, $prev[$j] + 1), $prev[$j-1] + $cost)
    }
    $prev = $cur
  }
  return $prev[$m]
}

function Fix-VoiceText([string]$text) {
  $t = $text.Trim().ToLower()
  foreach ($c in @(0x2019, 0x02BB, 0x2018, 0x0060, 0x02BC)) { $t = $t.Replace([string][char]$c, "'") }
  $verbs = @($OpenWords + $CloseWords + $ForceWords + $ListWords + $HelpWords + $Fillers + $FileWords + @($ExtMap.Keys))
  $names = @(); foreach ($a in $Apps) { foreach ($n in $a.names) { if (-not $n.Contains(' ')) { $names += $n } } }
  $out = @()
  foreach ($w in @($t -split '\s+' | Where-Object { $_ })) {
    # "ochpaint" kabi yopishib qolgan so'zlarni ajratish
    foreach ($v in @('och','yop','open','close')) {
      if ($w.StartsWith($v) -and $w.Length -ge ($v.Length + 3) -and -not ($verbs -contains $w) -and -not ($names -contains $w) -and -not (Find-App $w)) { $out += $v; $w = $w.Substring($v.Length); break }
    }
    if (($verbs -contains $w) -or ($names -contains $w) -or (Find-App $w)) { $out += $w; continue }
    $best = $null; $bd = 99
    foreach ($c in ($verbs + $names)) {
      if ($c.Contains(' ') -or $c.Length -lt 3) { continue }
      $d = Get-Lev $w $c
      if ($d -lt $bd) { $bd = $d; $best = $c }
    }
    $lim = if ($w.Length -le 3) { 0 } elseif ($w.Length -le 6) { 1 } else { 2 }
    if ($best -and $bd -le $lim) { $out += $best } else { $out += $w }
  }
  return ($out -join ' ')
}

# Google bir nechta variant qaytaradi: buyruqqa eng mosini tanlaydi
function Pick-Voice($alts) {
  $first = $null
  foreach ($a in $alts) {
    $fixed = Fix-VoiceText ([string]$a)
    $p = Parse-Command $fixed
    if (@('help','list') -contains $p.action) { return $fixed }
    if (@('open','close') -contains $p.action) {
      if (Find-App $p.name) { return $fixed }
      if (-not $first) { $first = $fixed }
    }
  }
  return $first
}

# ---------------- Brauzer ovozi: faqat shu kompyuterdan ulanadigan mahalliy server ----------------
$HttpCode = @'
param($port, $token, $queue, $html, $shared)
$hosts = @("localhost:$port", "127.0.0.1:$port")
$origins = @("http://localhost:$port", "http://127.0.0.1:$port")
$enc = [System.Text.Encoding]::UTF8
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$port/")
$l.Prefixes.Add("http://127.0.0.1:$port/")
try { $l.Start() } catch { 'ERR:' + $_.Exception.Message; return }
$shared.listener = $l
function Send($ctx, [int]$code, [string]$type, [string]$body) {
  $b = $enc.GetBytes($body)
  $ctx.Response.StatusCode = $code
  $ctx.Response.ContentType = $type + '; charset=utf-8'
  $ctx.Response.Headers.Add('Cache-Control', 'no-store')
  $ctx.Response.ContentLength64 = $b.Length
  $ctx.Response.OutputStream.Write($b, 0, $b.Length)
  $ctx.Response.OutputStream.Close()
}
while ($l.IsListening) {
  try { $ctx = $l.GetContext() } catch { break }
  try {
    $req = $ctx.Request
    $h = $req.Headers['Host']; $o = $req.Headers['Origin']
    # Boshqa saytlar (DNS rebinding / CSRF) buyruq yubora olmasin
    if ($hosts -notcontains $h) { Send $ctx 403 'text/plain' 'forbidden'; continue }
    if ($o -and ($origins -notcontains $o)) { Send $ctx 403 'text/plain' 'forbidden'; continue }
    if ($req.HttpMethod -eq 'GET' -and $req.Url.AbsolutePath -eq '/') {
      Send $ctx 200 'text/html' ($html.Replace('__TOKEN__', $token)); continue
    }
    if ($req.HttpMethod -eq 'POST' -and $req.Url.AbsolutePath -eq '/cmd') {
      if ($req.Headers['X-Token'] -ne $token) { Send $ctx 403 'text/plain' 'forbidden'; continue }
      $sr = New-Object System.IO.StreamReader($req.InputStream, $enc)
      $data = $sr.ReadToEnd() | ConvertFrom-Json
      $alts = @($data.alts | ForEach-Object { [string]$_ } | Select-Object -First 6)
      if ($alts.Count -eq 0) { Send $ctx 400 'text/plain' 'bad request'; continue }
      $item = [hashtable]::Synchronized(@{ alts = $alts; reply = ''; done = (New-Object System.Threading.ManualResetEventSlim($false)) })
      $queue.Enqueue($item)
      if (-not $item.done.Wait(90000)) { $item.reply = 'Vaqt tugadi' }
      Send $ctx 200 'application/json' (@{ reply = $item.reply } | ConvertTo-Json -Compress)
      continue
    }
    if ($req.HttpMethod -eq 'POST' -and $req.Url.AbsolutePath -eq '/ping') {
      if ($req.Headers['X-Token'] -ne $token) { Send $ctx 403 'text/plain' 'forbidden'; continue }
      $shared.ping = [DateTime]::UtcNow.Ticks
      Send $ctx 200 'application/json' (@{ neo = [bool]$shared.neo } | ConvertTo-Json -Compress); continue
    }
    Send $ctx 404 'text/plain' 'not found'
  } catch { try { Send $ctx 500 'text/plain' 'error' } catch { } }
}
'@

$VoicePage = @'
<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Yordamchi - ovoz</title>
<style>
body{font-family:Segoe UI,system-ui,sans-serif;background:#0f172a;color:#e2e8f0;margin:0;padding:16px;text-align:center}
#mic{padding:18px 38px;border-radius:44px;border:0;font-size:22px;background:#6366f1;color:#fff;cursor:pointer;margin:16px;display:inline-flex;gap:12px;align-items:center}
#mic.neo{background:#0f766e}
#mic.on{background:#dc2626;animation:p 1s infinite}
@keyframes p{50%{box-shadow:0 0 0 16px #dc262655}}
#st{min-height:1.5em;opacity:.9}
#log{text-align:left;max-width:520px;margin:12px auto;font-size:15px;line-height:1.6}
select,label{background:#1e293b;color:#e2e8f0;border:0;border-radius:8px;padding:6px 10px;margin:2px}
.me{color:#93c5fd}.bot{color:#86efac}.err{color:#fca5a5}
</style>
<h3 style="margin:4px">Yordamchi</h3>
<button id="mic"><span>&#127908;</span><span id="lbl">Eshitish</span></button>
<div id="st">Tugmani bosing, keyin ayting: "och paint". Tugma bosilmaguncha hech narsa eshitmaydi.</div>
<div><select id="lang"><option value="uz-UZ">O'zbekcha</option><option value="ru-RU">Русский</option><option value="en-US">English</option></select>
</div>
<div id="log"></div>
<script>
const TOKEN='__TOKEN__';
const SR=window.SpeechRecognition||window.webkitSpeechRecognition;
const mic=document.getElementById('mic'),lbl=document.getElementById('lbl'),st=document.getElementById('st'),logEl=document.getElementById('log'),lang=document.getElementById('lang');
// "Neo" deb chaqirish: Google bu so'zni turlicha yozishi mumkin, shuning uchun bir nechta variant qabul qilinadi
const WAKE_RE=/^(ne+y?o+n?|ni+y?o+|nayo|нео|нэо|нио|нейо|нэйо)$/;
function add(cls,t){const d=document.createElement('div');d.className=cls;d.textContent=t;logEl.prepend(d)}
if(!SR){st.textContent="Bu brauzerda ovoz tanish yo'q. Chrome yoki Edge'da oching.";mic.disabled=true}
let rec=null,on=false,tm=null,rt=null,neoOn=false,armedUntil=0,pingFails=0,netFail=false,denied=false;

function norm(t){return t.toLowerCase().replace(/[.,!?;:"'`\u2019\u02bb\u2018-]/g,' ').replace(/\s+/g,' ').trim()}
function stripWake(t){
  const w=norm(t).split(' ').filter(Boolean);
  if(!w.length)return null;
  if(WAKE_RE.test(w[0]))return w.slice(1).join(' ');
  if(w.length>1&&WAKE_RE.test(w[0]+w[1]))return w.slice(2).join(' ');
  return null;
}
function beep(){try{const c=new (window.AudioContext||window.webkitAudioContext)();const o=c.createOscillator(),g=c.createGain();o.connect(g);g.connect(c.destination);o.frequency.value=880;g.gain.value=0.08;o.start();setTimeout(()=>{try{o.stop();c.close()}catch(x){}},150)}catch(x){}}
async function post(alts){
  const res=await fetch('/cmd',{method:'POST',headers:{'Content-Type':'application/json','X-Token':TOKEN},body:JSON.stringify({alts:alts})});
  return (await res.json()).reply;
}
async function dispatch(alts){
  add('me','Siz: '+alts[0]);
  try{add('bot','Yordamchi: '+await post(alts))}catch(err){add('err',"Yordamchi bilan aloqa yo'q (dastur yopilganmi?)")}
}
function neoStatus(){
  if(!neoOn)return;
  mic.classList.remove('on');mic.classList.add('neo');lbl.textContent='Neo tinglayapti';
  st.textContent='Neo rejimi yoqilgan. "Neo" deng, keyin buyruq bering (yoki birdaniga: "Neo, och paint").';
}
function arm(){
  armedUntil=Date.now()+8000;beep();mic.classList.add('on');lbl.textContent='Eshitaman...';st.textContent='Eshitaman, buyruq bering...';
  post(['__WAKE__']).catch(()=>{});
  setTimeout(()=>{if(armedUntil&&Date.now()>=armedUntil){armedUntil=0;neoStatus()}},8200);
}
function handleResult(alts){
  if(!neoOn){dispatch(alts);return}
  if(armedUntil&&Date.now()<armedUntil){            // "Neo" dedingiz: keyingi gap buyruq
    armedUntil=0;
    const c=alts.map(a=>{const r=stripWake(a);return r===null?a:r}).filter(Boolean);
    if(c.length)dispatch(c);
    neoStatus();return;
  }
  let heard=false;const c=[];
  for(const a of alts){const r=stripWake(a);if(r!==null){heard=true;if(r)c.push(r)}}
  if(!heard)return;                                  // "Neo" deyilmagan: e'tibor bermaydi, saqlamaydi
  if(c.length)dispatch(c);else arm();
}
function setIdle(msg){on=false;if(!neoOn){mic.classList.remove('on');mic.classList.remove('neo')}lbl.textContent=neoOn?'Neo tinglayapti':'Eshitish';clearTimeout(tm);if(msg)st.textContent=msg}
function stopRec(){clearTimeout(rt);try{rec&&rec.stop()}catch(x){}}
function startRec(){
  if(on||!SR)return;
  rec=new SR();rec.lang=lang.value;rec.interimResults=false;rec.maxAlternatives=5;rec.continuous=neoOn;
  rec.onstart=()=>{on=true;netFail=false;
    if(neoOn){neoStatus()}else{mic.classList.add('on');lbl.textContent='Tinglayapman...';
      st.textContent="Gapiring. Gapingiz tugagach o'zi to'xtaydi.";tm=setTimeout(stopRec,10000)}};
  rec.onresult=e=>{
    for(let i=e.resultIndex;i<e.results.length;i++){
      const r=e.results[i];if(!r.isFinal)continue;
      const alts=[];for(let k=0;k<r.length;k++)alts.push(r[k].transcript);
      handleResult(alts);
    }
  };
  rec.onerror=e=>{
    if(e.error==='not-allowed'||e.error==='service-not-allowed'){denied=true;neoOn=false;st.textContent='Mikrofonga ruxsat bering (manzil satridagi belgi), keyin tugmani bosing.'}
    else if(e.error==='network'){netFail=true;st.textContent='Internet kerak (ovoz Google serveriga yuboriladi).'}
    else if(!neoOn){if(e.error==='no-speech')st.textContent='Ovoz eshitilmadi.';else if(e.error!=='aborted')st.textContent='Xato: '+e.error}
  };
  rec.onend=()=>{
    on=false;clearTimeout(tm);
    if(neoOn){rt=setTimeout(startRec,netFail?4000:300)}
    else setIdle(st.textContent.indexOf('Gapiring')===0?'Tayyor. Yana buyruq uchun tugmani bosing.':null);
  };
  try{rec.start()}catch(x){on=false;if(neoOn)rt=setTimeout(startRec,1000)}
}
function applyNeo(v){
  if(v&&denied)return;
  if(v===neoOn)return;
  neoOn=v;armedUntil=0;
  if(on){stopRec()}                                  // onend yangi rejimda qayta ishga tushiradi yoki bo'shatadi
  else if(neoOn){startRec()}
  else setIdle('Tayyor. Tugmani bosing, keyin ayting.');
  neoStatus();
}
mic.onclick=()=>{
  denied=false;
  if(neoOn){arm();return}                            // Neo yoqiq: tugma "Neo" deganingiz bilan teng
  if(on){stopRec()}else startRec();
};
document.addEventListener('keydown',e=>{if(e.code==='Space'&&e.target===document.body){e.preventDefault();mic.click()}});
async function ping(){
  try{
    const r=await fetch('/ping',{method:'POST',headers:{'X-Token':TOKEN},body:'1'});
    const d=await r.json();pingFails=0;applyNeo(!!d.neo);
  }catch(e){
    if(++pingFails>=3&&neoOn){applyNeo(false);st.textContent="Yordamchi bilan aloqa uzildi, Neo to'xtadi (mikrofon o'chirildi)."}
  }
}
ping();setInterval(ping,3000);
</script>
'@

if ($NoGui) { return }

# ====================== OYNA (GUI) ======================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

Add-Type @"
using System.Runtime.InteropServices;
public class KeyApi { [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey); }
"@

# Bitta nusxa: ikkinchi marta ochilsa, xabar beradi
$script:Mutex = New-Object System.Threading.Mutex($false, 'Local\YordamchiNemoApp')
if (-not $script:Mutex.WaitOne(0)) {
  if (-not $Hidden) {
    [void][System.Windows.Forms.MessageBox]::Show("Yordamchi allaqachon ishlayapti.`nEkranning pastki o'ng burchagidagi belgini (soat yonida) ikki marta bosing.", 'Yordamchi')
  }
  exit
}

$script:quit = $false
$script:voiceBusy = $false
$script:hkDown = $false
$script:VoiceInfo = Get-VoiceInfo
$StartupLnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Yordamchi.lnk'

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Yordamchi'
$form.Size = New-Object System.Drawing.Size(560, 440)
$form.StartPosition = 'CenterScreen'
$form.KeyPreview = $true

$log = New-Object System.Windows.Forms.TextBox
$log.Multiline = $true; $log.ReadOnly = $true; $log.ScrollBars = 'Vertical'
$log.Dock = 'Fill'; $log.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$log.BackColor = [System.Drawing.Color]::White

$panel = New-Object System.Windows.Forms.Panel
$panel.Dock = 'Bottom'; $panel.Height = 104

$inp = New-Object System.Windows.Forms.TextBox
$inp.Location = New-Object System.Drawing.Point(8, 8); $inp.Width = 418
$inp.Anchor = 'Top,Left,Right'; $inp.Font = New-Object System.Drawing.Font('Segoe UI', 12)

$btnMic = New-Object System.Windows.Forms.Button
$btnMic.Text = 'Gapirish (F2)'; $btnMic.Location = New-Object System.Drawing.Point(434, 6)
$btnMic.Size = New-Object System.Drawing.Size(106, 32); $btnMic.Anchor = 'Top,Right'

$btnOff = New-Object System.Windows.Forms.Button
$btnOff.Text = 'Oflayn ovoz'; $btnOff.Location = New-Object System.Drawing.Point(434, 42)
$btnOff.Size = New-Object System.Drawing.Size(106, 28); $btnOff.Anchor = 'Top,Right'
$btnOff.Visible = [bool]$script:VoiceInfo

$chk = New-Object System.Windows.Forms.CheckBox
$chk.Text = "Kompyuter yoqilganda o'zi ishga tushsin"; $chk.AutoSize = $true
$chk.Location = New-Object System.Drawing.Point(8, 48)
$chk.Checked = (Test-Path $StartupLnk)

$chkNeo = New-Object System.Windows.Forms.CheckBox
$chkNeo.Text = "Neo deb chaqirish (hands-free; mikrofon doim ochiq bo'ladi)"; $chkNeo.AutoSize = $true
$chkNeo.Location = New-Object System.Drawing.Point(8, 74)

$panel.Controls.AddRange(@($inp, $btnMic, $btnOff, $chk, $chkNeo))
$form.Controls.Add($log)
$form.Controls.Add($panel)

function Say([string]$who, [string]$text) { $log.AppendText("${who}: $text`r`n") }

function Show-Main {
  $form.Show(); $form.WindowState = 'Normal'; [void]$form.Activate(); $inp.Focus()
}

function Run-Text([string]$text) {
  Say 'Siz' $text
  try { Say 'Yordamchi' (Handle-Command $text) } catch { Say 'Yordamchi' "Xato: $($_.Exception.Message)" }
}

# ---- Startup ----
function Set-Startup([bool]$on) {
  if ($on) {
    $ws = New-Object -ComObject WScript.Shell
    $s = $ws.CreateShortcut($StartupLnk)
    $s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`" -Hidden"
    $s.WorkingDirectory = Split-Path $PSCommandPath
    $s.WindowStyle = 7
    $s.Save()
  } elseif (Test-Path $StartupLnk) { Remove-Item $StartupLnk -Force }
}
$chk.Add_Click({
  try {
    Set-Startup $chk.Checked
    if ($chk.Checked) { Say 'Yordamchi' "Endi kompyuter yoqilganda o'zi ishga tushadi (tray'da turadi). Faylni boshqa papkaga ko'chirsangiz, belgini qayta qo'ying." }
    else { Say 'Yordamchi' "Avtomatik ishga tushish o'chirildi." }
  } catch { Say 'Yordamchi' "Xato: $($_.Exception.Message)"; $chk.Checked = (Test-Path $StartupLnk) }
})

# ---- Ovoz ----
$voiceTimer = New-Object System.Windows.Forms.Timer
$voiceTimer.Interval = 200
function Finish-Voice([string]$text) {
  $script:voiceBusy = $false
  $btnMic.Enabled = $true; $btnMic.Text = 'Gapirish (F2)'
  if (-not $text) { Say 'Yordamchi' 'Ovoz eshitilmadi. Mikrofonni tekshirib, qayta urinib ko''ring.'; return }
  if ($text -like 'ERR:*') { Say 'Yordamchi' ('Ovozda xato (mikrofon?): ' + $text.Substring(4)); return }
  if ($text -like 'LOW:*') { Say 'Yordamchi' ('Aniq eshitmadim: "' + $text.Substring(4) + '". Qayta ayting.'); return }
  Say 'Siz (ovoz)' $text
  $p = Parse-Command $text
  if ($p.action -eq 'close') {
    if (-not (Confirm-Close $p.name)) { Say 'Yordamchi' 'Bekor qilindi.'; return }
  }
  try { Say 'Yordamchi' (Handle-Command $text) } catch { Say 'Yordamchi' "Xato: $($_.Exception.Message)" }
}
$voiceTimer.Add_Tick({
  if ($script:voiceHandle -and $script:voiceHandle.IsCompleted) {
    $voiceTimer.Stop()
    $text = ''
    try { $out = @($script:voicePs.EndInvoke($script:voiceHandle)); if ($out.Count -gt 0) { $text = [string]$out[0] } }
    catch { $text = 'ERR:' + $_.Exception.Message }
    try { $script:voicePs.Dispose() } catch { }
    $script:voiceHandle = $null
    Finish-Voice $text
  }
})
function Start-OfflineVoice {
  if ($script:voiceBusy) { return }
  $vi = $script:VoiceInfo
  if (-not $vi) {
    Say 'Yordamchi' ("Bu kompyuterda ovoz tanish uchun rus yoki ingliz tili topilmadi. " + $script:VoiceDiag)
    Say 'Yordamchi' $VoiceFix
    return
  }
  $script:voiceBusy = $true
  $btnMic.Enabled = $false; $btnMic.Text = 'Tinglayapman...'
  Say 'Yordamchi' ("Tinglayapman (" + $vi.culture + "). Ayting: " + $vi.set.example)
  $script:voicePs = [powershell]::Create()
  [void]$script:voicePs.AddScript($VoiceCode).AddArgument($vi.culture).AddArgument($vi.set.verbs).AddArgument($vi.set.apps)
  $script:voiceHandle = $script:voicePs.BeginInvoke()
  $voiceTimer.Start()
}
function Confirm-Close([string]$name) {
  $ow = New-Object System.Windows.Forms.Form
  $ow.TopMost = $true; $ow.ShowInTaskbar = $false; $ow.Opacity = 0
  $ow.StartPosition = 'CenterScreen'; $ow.Size = New-Object System.Drawing.Size(1, 1)
  $ow.Show()
  try { $ans = [System.Windows.Forms.MessageBox]::Show($ow, "Yopaymi: $name ?`nSaqlanmagan ish yo'qolishi mumkin.", 'Tasdiqlash', 'YesNo', 'Question') }
  finally { $ow.Dispose() }
  return ($ans -eq 'Yes')
}

# Brauzerdan kelgan ovoz buyrug'i (asosiy oyna oqimida bajariladi)
function Process-Voice($alts) {
  if ([string]$alts[0] -eq '__WAKE__') {
    try { [System.Media.SystemSounds]::Asterisk.Play() } catch { }
    try { $tray.ShowBalloonTip(1500, 'Neo', 'Eshitaman...', [System.Windows.Forms.ToolTipIcon]::None) } catch { }
    return 'ok'
  }
  $cmd = Pick-Voice $alts
  $heard = [string]$alts[0]
  if (-not $cmd) { Say 'Siz (ovoz)' $heard; $m = "Tushunmadim: $heard"; Say 'Yordamchi' $m; return $m }
  $shown = if ($cmd -ne $heard.ToLower()) { "$heard  ->  $cmd" } else { $heard }
  Say 'Siz (ovoz)' $shown
  $p = Parse-Command $cmd
  if ($p.action -eq 'close') {
    if (-not (Confirm-Close $p.name)) { Say 'Yordamchi' 'Bekor qilindi.'; return 'Bekor qilindi' }
  }
  $r = Handle-Command $cmd
  Say 'Yordamchi' $r
  return $r
}

function Get-VoiceWindowAlive {
  if ([long]$script:Shared.ping -le 0) { return $false }
  return ((([DateTime]::UtcNow.Ticks - [long]$script:Shared.ping) / 10000000) -lt 8)
}

# Ovoz oynasini ochadi (ochiq bo'lsa, yangisini ochmaydi). $minimized = true: yig'ilgan holda ochadi
function Open-VoiceWindow([bool]$minimized) {
  if (-not $script:WebOk) { return $false }
  if (Get-VoiceWindowAlive) {
    if (-not $minimized) { try { Add-Type -AssemblyName Microsoft.VisualBasic; [Microsoft.VisualBasic.Interaction]::AppActivate('Yordamchi - ovoz') } catch { } }
    return $true
  }
  $url = "http://localhost:$($script:Port)/"
  $cargs = @("--app=$url", '--window-size=460,560')
  if ($minimized) { $cargs += '--start-minimized' }
  foreach ($b in @('chrome', 'msedge')) {
    try { Start-Process $b -ArgumentList $cargs -ErrorAction Stop; return $true } catch { }
  }
  try { Start-Process $url; return $true } catch { return $false }
}

function Start-Voice {
  if (-not $script:WebOk) {
    Say 'Yordamchi' ('Brauzer orqali ovoz ishga tushmadi: ' + $script:WebErr)
    if ($script:VoiceInfo) { Start-OfflineVoice } else { Say 'Yordamchi' $VoiceFix }
    return
  }
  $was = Get-VoiceWindowAlive
  if (Open-VoiceWindow $false) {
    if ($was) { Say 'Yordamchi' "Ovoz oynasi allaqachon ochiq. Undagi 'Eshitish' tugmasini bosing (yoki Probel)." }
    else { Say 'Yordamchi' "Ovoz oynasi ochildi. 'Eshitish' tugmasini bosib gapiring (birinchi marta mikrofonga ruxsat so'raydi). Tugma bosilmaguncha eshitmaydi." }
  } else { Say 'Yordamchi' "Brauzerni ochib bo'lmadi. Chrome o'rnatilganini tekshiring." }
}

# ---- Neo rejimi sozlamasi (kompyuter yoqilganda ham saqlanadi) ----
$SettingsFile = Join-Path $env:APPDATA 'Yordamchi.settings.json'
function Save-Settings {
  try { (@{ neo = [bool]$script:Shared.neo } | ConvertTo-Json -Compress) | Set-Content -Path $SettingsFile -Encoding UTF8 } catch { }
}
function Load-NeoSetting {
  try { $j = Get-Content -Path $SettingsFile -Raw -ErrorAction Stop | ConvertFrom-Json; return [bool]$j.neo } catch { return $false }
}
$chkNeo.Add_Click({
  $script:Shared.neo = [bool]$chkNeo.Checked
  Save-Settings
  if ($chkNeo.Checked) {
    if (Open-VoiceWindow $false) {
      Say 'Yordamchi' "Neo rejimi yoqildi. Chrome oynasi ochildi: mikrofonga ruxsat so'ralsa 'Allow' ni bosing. Keyin 'Neo' deng, signal chiqadi, buyruq bering (yoki birdaniga: 'Neo, och paint')."
      Say 'Yordamchi' "Diqqat: bu rejimda mikrofon doim ochiq, gaplaringiz Google'ga yuboriladi; faqat 'Neo' dan keyingi gap bajariladi. O'chirish: katakchani oling."
    } else {
      Say 'Yordamchi' "Ovoz oynasini ochib bo'lmadi (Chrome o'rnatilganmi?). Neo yoqilmadi."
      $chkNeo.Checked = $false; $script:Shared.neo = $false; Save-Settings
    }
  } else {
    Say 'Yordamchi' "Neo rejimi o'chirildi. Mikrofon endi faqat 'Eshitish' tugmasi bosilganda ishlaydi."
  }
})

$btnMic.Add_Click({ Start-Voice })
$btnOff.Add_Click({ Start-OfflineVoice })

# ---- Klaviatura ----
$history = New-Object System.Collections.ArrayList
$script:hpos = 0
$inp.Add_KeyDown({
  if ($_.KeyCode -eq 'Return') {
    $_.SuppressKeyPress = $true
    $t = $inp.Text.Trim(); $inp.Clear()
    if ($t) { [void]$history.Add($t); $script:hpos = $history.Count; Run-Text $t }
  } elseif ($_.KeyCode -eq 'Up' -and $history.Count -gt 0) {
    $_.SuppressKeyPress = $true
    if ($script:hpos -gt 0) { $script:hpos-- }; $inp.Text = $history[$script:hpos]; $inp.SelectionStart = $inp.Text.Length
  } elseif ($_.KeyCode -eq 'Down') {
    $_.SuppressKeyPress = $true
    if ($script:hpos -lt $history.Count - 1) { $script:hpos++; $inp.Text = $history[$script:hpos] } else { $script:hpos = $history.Count; $inp.Clear() }
  }
})
$form.Add_KeyDown({ if ($_.KeyCode -eq 'F2') { Start-Voice } })

# ---- Global tugmalar: Ctrl+Alt+Y (oyna yashirin bo'lsa ham) ----
$hk = New-Object System.Windows.Forms.Timer
$hk.Interval = 120
$hk.Add_Tick({
  $d = (([int][KeyApi]::GetAsyncKeyState(0x11)) -band 0x8000) -and (([int][KeyApi]::GetAsyncKeyState(0x12)) -band 0x8000) -and (([int][KeyApi]::GetAsyncKeyState(0x59)) -band 0x8000)
  if ($d -and -not $script:hkDown) { Start-Voice }
  $script:hkDown = [bool]$d
})
$hk.Start()

# ---- Tray (soat yonidagi belgi) ----
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Icon = [System.Drawing.SystemIcons]::Application
$tray.Text = 'Yordamchi (Ctrl+Alt+Y - ovoz)'
$tray.Visible = $true
$menu = New-Object System.Windows.Forms.ContextMenuStrip
[void]$menu.Items.Add('Ochish', $null, { Show-Main })
[void]$menu.Items.Add('Chiqish', $null, { $script:quit = $true; $form.Close() })
$tray.ContextMenuStrip = $menu
$tray.Add_DoubleClick({ Show-Main })

# X tugmasi oynani yopmaydi, faqat yashiradi (to'liq chiqish: tray -> Chiqish)
$form.Add_FormClosing({
  param($s, $e)
  if ((-not $script:quit) -and $e.CloseReason -eq 'UserClosing') { $e.Cancel = $true; $form.Hide() }
})
$form.Add_Shown({ if ($Hidden) { $form.Hide() } else { $inp.Focus() } })

# ---- Brauzer ovozi serveri ----
$script:Port = 47831
$script:Token = [guid]::NewGuid().ToString('N')
$script:Q = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
$script:Shared = [hashtable]::Synchronized(@{ listener = $null; ping = [long]0; neo = $false })
$script:WebOk = $false; $script:WebErr = ''
$script:HttpPs = [powershell]::Create()
[void]$script:HttpPs.AddScript($HttpCode).AddArgument($script:Port).AddArgument($script:Token).AddArgument($script:Q).AddArgument($VoicePage).AddArgument($script:Shared)
$script:HttpHandle = $script:HttpPs.BeginInvoke()
Start-Sleep -Milliseconds 800
if ($script:HttpHandle.IsCompleted) {
  $o = @($script:HttpPs.EndInvoke($script:HttpHandle))
  $script:WebErr = if ($o.Count -gt 0) { [string]$o[0] } else { "noma'lum xato" }
} else { $script:WebOk = $true }
$webTimer = New-Object System.Windows.Forms.Timer
$webTimer.Interval = 150
$webTimer.Add_Tick({
  $item = $null
  while ($script:Q.TryDequeue([ref]$item)) {
    try { $reply = Process-Voice $item.alts } catch { $reply = 'Xato: ' + $_.Exception.Message }
    $item.reply = [string]$reply
    $item.done.Set()
    $item = $null
  }
})
$webTimer.Start()

if (Load-NeoSetting) {
  $script:Shared.neo = $true; $chkNeo.Checked = $true
  if ($script:WebOk) { [void](Open-VoiceWindow $true) }
}

Say 'Yordamchi' "Salom! Yozing: 'och paint', 'yop chrome', ro'yxat. 'yordam' - barcha buyruqlar."
Say 'Yordamchi' "Ovoz (o'zbekcha): Gapirish tugmasi, F2 yoki Ctrl+Alt+Y - ovoz oynasi ochiladi; undagi 'Eshitish' tugmasini bosganingizdagina eshitadi (Chrome va internet kerak)."
if ($script:VoiceInfo) { Say 'Yordamchi' ("Oflayn ovoz ham bor ('Oflayn ovoz' tugmasi): " + $script:VoiceInfo.culture + ", " + $script:VoiceInfo.set.example) }
if (-not $script:WebOk) { Say 'Yordamchi' ('Diqqat: brauzer ovozi serveri ishga tushmadi: ' + $script:WebErr) }

[System.Windows.Forms.Application]::Run($form)

$hk.Stop(); $webTimer.Stop(); $tray.Visible = $false; $tray.Dispose()
try { $script:Shared.listener.Close() } catch { }
$script:Mutex.ReleaseMutex()
exit
