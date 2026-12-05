# build_data.ps1 - Genera site/data/* para el grafo de referencias cruzadas (RV 1909).
# (Python y Node no estan disponibles en esta maquina; se usa PowerShell 5.1.)
# Uso:
#   powershell -NoProfile -File build_data.ps1 -RefsFile <cross_references.txt> -UsfmDir <dir con *.usfm> -OutDir <site\data> [-MinVotes N] [-TargetBytes 4200000]
param(
  [Parameter(Mandatory=$true)][string]$RefsFile,
  [Parameter(Mandatory=$true)][string]$UsfmDir,
  [Parameter(Mandatory=$true)][string]$OutDir,
  [int]$MinVotes = -1,
  [int]$TargetBytes = 4200000,
  [string]$TextSource = 'https://ebible.org/Scriptures/spaRV1909_usfm.zip'
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$inv = [Globalization.CultureInfo]::InvariantCulture

# osis | usfm | nombre | abbr | t | genre
$gP='Pentateuco'; $gH='Históricos'; $gPo='Poéticos'; $gPMay='Profetas mayores'; $gPMen='Profetas menores'
$gE='Evangelios'; $gA='Hechos'; $gEP='Epístolas paulinas'; $gEG='Epístolas generales'; $gAp='Apocalipsis'
$BK = @(
 @('Gen','GEN','Génesis','Gn','AT',$gP), @('Exod','EXO','Éxodo','Ex','AT',$gP), @('Lev','LEV','Levítico','Lv','AT',$gP),
 @('Num','NUM','Números','Nm','AT',$gP), @('Deut','DEU','Deuteronomio','Dt','AT',$gP),
 @('Josh','JOS','Josué','Jos','AT',$gH), @('Judg','JDG','Jueces','Jue','AT',$gH), @('Ruth','RUT','Rut','Rt','AT',$gH),
 @('1Sam','1SA','1 Samuel','1S','AT',$gH), @('2Sam','2SA','2 Samuel','2S','AT',$gH),
 @('1Kgs','1KI','1 Reyes','1R','AT',$gH), @('2Kgs','2KI','2 Reyes','2R','AT',$gH),
 @('1Chr','1CH','1 Crónicas','1Cr','AT',$gH), @('2Chr','2CH','2 Crónicas','2Cr','AT',$gH),
 @('Ezra','EZR','Esdras','Esd','AT',$gH), @('Neh','NEH','Nehemías','Neh','AT',$gH), @('Esth','EST','Ester','Est','AT',$gH),
 @('Job','JOB','Job','Job','AT',$gPo), @('Ps','PSA','Salmos','Sal','AT',$gPo), @('Prov','PRO','Proverbios','Pr','AT',$gPo),
 @('Eccl','ECC','Eclesiastés','Ec','AT',$gPo), @('Song','SNG','Cantares','Cnt','AT',$gPo),
 @('Isa','ISA','Isaías','Is','AT',$gPMay), @('Jer','JER','Jeremías','Jer','AT',$gPMay), @('Lam','LAM','Lamentaciones','Lm','AT',$gPMay),
 @('Ezek','EZK','Ezequiel','Ez','AT',$gPMay), @('Dan','DAN','Daniel','Dn','AT',$gPMay),
 @('Hos','HOS','Oseas','Os','AT',$gPMen), @('Joel','JOL','Joel','Jl','AT',$gPMen), @('Amos','AMO','Amós','Am','AT',$gPMen),
 @('Obad','OBA','Abdías','Abd','AT',$gPMen), @('Jonah','JON','Jonás','Jon','AT',$gPMen), @('Mic','MIC','Miqueas','Miq','AT',$gPMen),
 @('Nah','NAM','Nahúm','Nah','AT',$gPMen), @('Hab','HAB','Habacuc','Hab','AT',$gPMen), @('Zeph','ZEP','Sofonías','Sof','AT',$gPMen),
 @('Hag','HAG','Hageo','Hag','AT',$gPMen), @('Zech','ZEC','Zacarías','Zac','AT',$gPMen), @('Mal','MAL','Malaquías','Mal','AT',$gPMen),
 @('Matt','MAT','Mateo','Mt','NT',$gE), @('Mark','MRK','Marcos','Mr','NT',$gE), @('Luke','LUK','Lucas','Lc','NT',$gE), @('John','JHN','Juan','Jn','NT',$gE),
 @('Acts','ACT','Hechos','Hch','NT',$gA),
 @('Rom','ROM','Romanos','Ro','NT',$gEP), @('1Cor','1CO','1 Corintios','1Co','NT',$gEP), @('2Cor','2CO','2 Corintios','2Co','NT',$gEP),
 @('Gal','GAL','Gálatas','Gá','NT',$gEP), @('Eph','EPH','Efesios','Ef','NT',$gEP), @('Phil','PHP','Filipenses','Fil','NT',$gEP),
 @('Col','COL','Colosenses','Col','NT',$gEP), @('1Thess','1TH','1 Tesalonicenses','1Ts','NT',$gEP), @('2Thess','2TH','2 Tesalonicenses','2Ts','NT',$gEP),
 @('1Tim','1TI','1 Timoteo','1Ti','NT',$gEP), @('2Tim','2TI','2 Timoteo','2Ti','NT',$gEP), @('Titus','TIT','Tito','Tit','NT',$gEP),
 @('Phlm','PHM','Filemón','Flm','NT',$gEP),
 @('Heb','HEB','Hebreos','He','NT',$gEG), @('Jas','JAS','Santiago','Stg','NT',$gEG), @('1Pet','1PE','1 Pedro','1P','NT',$gEG),
 @('2Pet','2PE','2 Pedro','2P','NT',$gEG), @('1John','1JN','1 Juan','1Jn','NT',$gEG), @('2John','2JN','2 Juan','2Jn','NT',$gEG),
 @('3John','3JN','3 Juan','3Jn','NT',$gEG), @('Jude','JUD','Judas','Jud','NT',$gEG),
 @('Rev','REV','Apocalipsis','Ap','NT',$gAp)
)
if ($BK.Count -ne 66) { throw "Tabla de libros: $($BK.Count) != 66" }

function JStr([string]$s) {
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append('"')
  foreach ($ch in $s.ToCharArray()) {
    $c = [int]$ch
    if ($ch -eq '"') { [void]$sb.Append('\"') }
    elseif ($ch -eq '\') { [void]$sb.Append('\\') }
    elseif ($c -lt 32) { [void]$sb.Append(('\u{0:x4}' -f $c)) }
    else { [void]$sb.Append($ch) }
  }
  [void]$sb.Append('"')
  $sb.ToString()
}

New-Item -ItemType Directory -Force $OutDir | Out-Null
New-Item -ItemType Directory -Force (Join-Path $OutDir 'text') | Out-Null

# ---------------- Texto ----------------
$text = @{}          # b -> List of string[]
$chCounts = @{}      # b -> int[]
$verseSet = New-Object 'System.Collections.Generic.HashSet[int]'
$reOpen  = [regex]'\\\+?[a-z0-9]+ '
$reClose = [regex]'\\\+?[a-z0-9]+\*'
$reAttr  = [regex]'\|[^\\]*'
$reWs    = [regex]'\s+'
for ($i = 0; $i -lt 66; $i++) {
  $b = $i + 1
  $file = Get-ChildItem -Path $UsfmDir -Filter "*-$($BK[$i][1])*.usfm" | Select-Object -First 1
  if (-not $file) { throw "Falta USFM para $($BK[$i][1])" }
  $chapters = New-Object System.Collections.Generic.List[object]
  $cur = $null; $curC = 0; $curV = 0
  foreach ($line in [IO.File]::ReadAllLines($file.FullName, $utf8)) {
    if ($line -match '^\\c (\d+)') {
      $curC = [int]$Matches[1]
      if ($curC -ne $chapters.Count + 1) { throw "$($BK[$i][0]): capitulo $curC fuera de orden" }
      $cur = New-Object System.Collections.Generic.List[string]; $chapters.Add($cur); $curV = 0
    } elseif ($line -match '^\\v (\d+)\s+(.*)$') {
      $vn = [int]$Matches[1]; $t = $Matches[2]
      if ($vn -ne $curV + 1) { throw "$($BK[$i][0]) $curC`:$vn fuera de orden" }
      $curV = $vn
      $t = $reAttr.Replace($t, '')
      $t = $reClose.Replace($t, '')
      $t = $reOpen.Replace($t, '')
      $t = $t.Replace([string][char]0xB6, '')
      $t = $reWs.Replace($t, ' ').Trim()
      if ($t.Contains('\') -or $t.Contains('|')) { throw "Marcas residuales en $($BK[$i][0]) $curC`:$vn : $t" }
      $cur.Add($t)
      [void]$verseSet.Add($b * 1000000 + $curC * 1000 + $vn)
    } elseif ($line -match '^\\(q|m|p|b|s|d|li|nb)\d*\s+\S') {
      throw "Linea de texto no manejada en $($BK[$i][0]): $line"
    }
  }
  $text[$b] = $chapters
  $chCounts[$b] = [int[]]($chapters | ForEach-Object { $_.Count })
}
# cumulative chapter offsets
$gOff = New-Object 'int[]' 68
$tot = 0
for ($b = 1; $b -le 66; $b++) { $gOff[$b] = $tot; $tot += $chCounts[$b].Count }
if ($tot -ne 1189) { Write-Warning "Capitulos totales: $tot (esperado 1189)" }

# books.json / text
$sbB = New-Object System.Text.StringBuilder
[void]$sbB.Append('[')
for ($i = 0; $i -lt 66; $i++) {
  $b = $i + 1
  if ($i -gt 0) { [void]$sbB.Append(',') }
  [void]$sbB.Append(('{{"b":{0},"osis":{1},"name":{2},"abbr":{3},"t":{4},"genre":{5},"ch":[{6}]}}' -f $b,(JStr $BK[$i][0]),(JStr $BK[$i][2]),(JStr $BK[$i][3]),(JStr $BK[$i][4]),(JStr $BK[$i][5]),($chCounts[$b] -join ',')))
  # text file
  $tb = New-Object System.Text.StringBuilder
  [void]$tb.Append('[')
  $ci = 0
  foreach ($ch in $text[$b]) {
    if ($ci++ -gt 0) { [void]$tb.Append(',') }
    [void]$tb.Append('[')
    $vi = 0
    foreach ($v in $ch) { if ($vi++ -gt 0) { [void]$tb.Append(',') }; [void]$tb.Append((JStr $v)) }
    [void]$tb.Append(']')
  }
  [void]$tb.Append(']')
  [IO.File]::WriteAllText((Join-Path $OutDir "text\$($BK[$i][0]).json"), $tb.ToString(), $utf8)
}
[void]$sbB.Append(']')
[IO.File]::WriteAllText((Join-Path $OutDir 'books.json'), $sbB.ToString(), $utf8)

# ---------------- Referencias ----------------
$osisIdx = @{}
for ($i = 0; $i -lt 66; $i++) { $osisIdx[$BK[$i][0]] = $i + 1 }

function ParseVerse([string]$s) {   # -> @(book, id) o $null
  $p = $s.Split('.')
  if ($p.Count -ne 3) { return $null }
  if (-not $osisIdx.ContainsKey($p[0])) { return $null }
  $b = $osisIdx[$p[0]]
  return ,@($b, ($b * 1000000 + [int]$p[1] * 1000 + [int]$p[2]))
}

$recFrom = New-Object 'System.Collections.Generic.List[int]'
$recTo = New-Object 'System.Collections.Generic.List[int]'
$recEnd = New-Object 'System.Collections.Generic.List[int]'
$recVotes = New-Object 'System.Collections.Generic.List[int]'
$refsTotal = 0; $dropped = 0; $negative = 0; $crossBook = 0; $clamped = 0
$unknown = @{}
foreach ($line in [IO.File]::ReadLines($RefsFile, $utf8)) {
  if ($line.Length -eq 0 -or $line[0] -eq '#' -or $line.StartsWith('From Verse')) { continue }
  $f = $line.Split("`t")
  if ($f.Count -lt 3) { continue }
  $votes = 0
  if (-not [int]::TryParse($f[2], [ref]$votes)) { continue }
  if ($votes -le 0) { $negative++; continue }
  $refsTotal++
  $fromP = ParseVerse ($f[0].Split('-')[0])
  $toParts = $f[1].Split('-')
  $toP = ParseVerse $toParts[0]
  if ($null -eq $fromP -or $null -eq $toP) { $dropped++; $unknown[$f[0] + ' ' + $f[1]] = 1; continue }
  $from = $fromP[1]; $to = $toP[1]
  if (-not $verseSet.Contains($from) -or -not $verseSet.Contains($to)) { $dropped++; continue }
  $end = 0
  if ($toParts.Count -gt 1) {
    $endP = ParseVerse $toParts[1]
    if ($null -ne $endP) {
      if ($endP[0] -ne $toP[0]) { $crossBook++ }
      else {
        $e = $endP[1]
        if (-not $verseSet.Contains($e)) {
          $clamped++
          $eb = $endP[0]; $ec = [int](($e % 1000000) / 1000); $ev = $e % 1000
          $cc = $chCounts[$eb]
          if ($ec -gt $cc.Count) { $ec = $cc.Count; $ev = $cc[$ec - 1] }
          elseif ($ev -gt $cc[$ec - 1]) { $ev = $cc[$ec - 1] }
          $e = $eb * 1000000 + $ec * 1000 + $ev
        }
        if ($e -gt $to) { $end = $e }
      }
    }
  }
  $recFrom.Add($from); $recTo.Add($to); $recEnd.Add($end); $recVotes.Add($votes)
}
$n = $recFrom.Count
Write-Host "refs votes>0: $refsTotal ; validas: $n ; descartadas: $dropped ; votos<=0: $negative ; rangos entre libros: $crossBook ; fin ajustado: $clamped"

# ordenar por from asc, votes desc
$keys = New-Object 'long[]' $n
$idx = New-Object 'int[]' $n
for ($i = 0; $i -lt $n; $i++) { $keys[$i] = [long]$recFrom[$i] * 10000 + (9999 - [Math]::Min($recVotes[$i], 9999)); $idx[$i] = $i }
[Array]::Sort($keys, $idx)

# elegir minVotes
$sizeByVote = @{}
for ($k = 0; $k -lt $n; $k++) {
  $i = $idx[$k]
  $len = 1 + 8 + 1 + 8 + 1 + $(if ($recEnd[$i] -eq 0) { 1 } else { 8 }) + 1 + $recVotes[$i].ToString().Length + 1 + 1
  $v = $recVotes[$i]
  if ($sizeByVote.ContainsKey($v)) { $sizeByVote[$v] += $len } else { $sizeByVote[$v] = $len }
}
if ($MinVotes -lt 0) {
  $maxV = [int]($sizeByVote.Keys | Measure-Object -Maximum).Maximum
  $acc = 0; $MinVotes = $maxV + 1
  for ($v = $maxV; $v -ge 1; $v--) {
    if ($sizeByVote.ContainsKey($v)) { $acc += $sizeByVote[$v] }
    if ($acc -gt $TargetBytes) { break }
    $MinVotes = $v
  }
}
Write-Host "minVotes = $MinVotes"

$sbR = New-Object System.Text.StringBuilder
[void]$sbR.Append("[`n")
$included = 0
for ($k = 0; $k -lt $n; $k++) {
  $i = $idx[$k]
  if ($recVotes[$i] -lt $MinVotes) { continue }
  if ($included -gt 0) { [void]$sbR.Append(",`n") }
  [void]$sbR.Append("[$($recFrom[$i]),$($recTo[$i]),$($recEnd[$i]),$($recVotes[$i])]")
  $included++
}
[void]$sbR.Append("`n]`n")
[IO.File]::WriteAllText((Join-Path $OutDir 'refs.json'), $sbR.ToString(), $utf8)

# ---------------- Capitulos ----------------
function GIdx([int]$id) { $gOff[[int]($id / 1000000)] + [int](($id % 1000000) / 1000) - 1 }
# Umbrales de votos: para cada par se guarda cuantas refs tienen votos >= cada umbral.
$VT = @(1,2,3,4,5,6,8,10,15,20,30,50,100)
$nT = $VT.Count
$refsByMin = New-Object 'long[]' $nT
$linksByMin = New-Object 'long[]' $nT
$pairCnt = New-Object 'System.Collections.Generic.Dictionary[long,int]'
$pairSum = New-Object 'System.Collections.Generic.Dictionary[long,long]'
$pairT = New-Object 'System.Collections.Generic.Dictionary[long,int[]]'
for ($i = 0; $i -lt $n; $i++) {
  $v = $recVotes[$i]
  for ($j = 0; $j -lt $nT; $j++) { if ($v -ge $VT[$j]) { $refsByMin[$j]++ } else { break } }
  $g1 = GIdx $recFrom[$i]; $g2 = GIdx $recTo[$i]
  if ($g1 -eq $g2) { continue }
  if ($g1 -gt $g2) { $t = $g1; $g1 = $g2; $g2 = $t }
  $key = [long]$g1 * 2048 + $g2
  if ($pairCnt.ContainsKey($key)) { $pairCnt[$key]++; $pairSum[$key] += $v } else { $pairCnt[$key] = 1; $pairSum[$key] = $v; $pairT[$key] = New-Object 'int[]' $nT }
  $arr = $pairT[$key]
  for ($j = 0; $j -lt $nT; $j++) { if ($v -ge $VT[$j]) { $arr[$j]++ } else { break } }
}
$pk = New-Object 'long[]' $pairCnt.Count
$pairCnt.Keys.CopyTo($pk, 0)
[Array]::Sort($pk)
$sbC = New-Object System.Text.StringBuilder
[void]$sbC.Append("[`n")
$first = $true
foreach ($key in $pk) {
  if (-not $first) { [void]$sbC.Append(",`n") }; $first = $false
  # [gFrom, gTo, count(votos>=1), sumVotes, count(votos>=T[1]), count(votos>=T[2]), ...] sin ceros finales
  $arr = $pairT[$key]
  $last = 0
  for ($j = 1; $j -lt $nT; $j++) { if ($arr[$j] -gt 0) { $last = $j; $linksByMin[$j]++ } }
  $linksByMin[0]++
  $extra = ''
  for ($j = 1; $j -le $last; $j++) { $extra += ',' + $arr[$j] }
  [void]$sbC.Append("[$([long][Math]::Floor($key / 2048)),$($key % 2048),$($pairCnt[$key]),$($pairSum[$key])$extra]")
}
[void]$sbC.Append("`n]`n")
[IO.File]::WriteAllText((Join-Path $OutDir 'chapters.json'), $sbC.ToString(), $utf8)

# ---------------- Meta ----------------
$meta = '{"text":{"name":"Reina-Valera 1909","license":"Dominio público","source":' + (JStr $TextSource) + '},' +
  '"refs":{"name":"OpenBible.info Cross References","license":"CC BY","source":"https://www.openbible.info/labs/cross-references/","note":"Derivado del Treasury of Scripture Knowledge"},' +
  '"minVotes":' + $MinVotes + ',"refsTotal":' + $refsTotal + ',"refsIncluded":' + $included + ',"refsDropped":' + $dropped +
  ',"chapterLinks":' + $pk.Count + ',"refsValid":' + $n +
  ',"voteThresholds":[' + ($VT -join ',') + '],"refsByMinVotes":[' + ($refsByMin -join ',') + '],"linksByMinVotes":[' + ($linksByMin -join ',') + ']' +
  ',"generated":"' + (Get-Date -Format 'yyyy-MM-dd') + '"}'
[IO.File]::WriteAllText((Join-Path $OutDir 'meta.json'), $meta, $utf8)
Write-Host "included=$included chapterLinks=$($pk.Count) verses=$($verseSet.Count) chapters=$tot"
if ($unknown.Count -gt 0) { Write-Host "Ejemplos con libro desconocido:"; $unknown.Keys | Select-Object -First 5 }
