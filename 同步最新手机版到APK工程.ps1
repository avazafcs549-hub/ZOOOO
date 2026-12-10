param(
  [string]$MobileHtmlPath = ''
)

$ErrorActionPreference = 'Stop'
$apkRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projRoot = Split-Path -Parent $apkRoot
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

if ([string]::IsNullOrWhiteSpace($MobileHtmlPath)) {
  $MobileHtmlPath = Join-Path $projRoot '动物园大乱斗-手机横屏试玩版-含构筑与P2P联机.html'
}

if (-not (Test-Path -LiteralPath $MobileHtmlPath)) {
  throw "未找到手机横屏试玩版 HTML: $MobileHtmlPath"
}

$assetsDir = Join-Path $apkRoot 'app\src\main\assets'
if (-not (Test-Path -LiteralPath $assetsDir)) {
  New-Item -ItemType Directory -Path $assetsDir -Force | Out-Null
}

$html = [System.IO.File]::ReadAllText($MobileHtmlPath, $utf8NoBom)

# 提取内嵌 JSON 并拆分为 data-core.js（英雄/卡牌/棋盘/套牌）与 data-bgm.js（BGM歌单），
# 让工程内每个文件都严格小于 25 MB，既加速安卓 WebView 解析，也支持直接网页上传 GitHub！
$jsonPattern = '<script id="hs-trial-baked-json" type="application/json">\s*(.*?)\s*</script>'
$m = [regex]::Match($html, $jsonPattern, [System.Text.RegularExpressions.RegexOptions]::Singleline)
if (-not $m.Success) {
  throw "未能在手机版 HTML 中找到 #hs-trial-baked-json 数据块！"
}

$rawJson = $m.Groups[1].Value.Trim()
Add-Type -AssemblyName System.Web.Extensions
$ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$ser.MaxJsonLength = [int]::MaxValue

$coreJsPath = Join-Path $assetsDir 'data-core.js'
$bgmJsPath = Join-Path $assetsDir 'data-bgm.js'

if ($rawJson.Length -gt 2) {
  $obj = $ser.DeserializeObject($rawJson)
  $bgmObj = $null
  if ($obj -is [System.Collections.IDictionary] -and $obj.ContainsKey('bgm')) {
    $bgmObj = $obj['bgm']
    $null = $obj.Remove('bgm')
  }
  $coreJson = $ser.Serialize($obj)
  $bgmJson = if ($null -ne $bgmObj) { $ser.Serialize($bgmObj) } else { 'null' }
  [System.IO.File]::WriteAllText($coreJsPath, "window.__HS_APK_CORE__ = $coreJson;", $utf8NoBom)
  [System.IO.File]::WriteAllText($bgmJsPath, "window.__HS_APK_BGM__ = $bgmJson;", $utf8NoBom)
} else {
  [System.IO.File]::WriteAllText($coreJsPath, "window.__HS_APK_CORE__ = null;", $utf8NoBom)
  [System.IO.File]::WriteAllText($bgmJsPath, "window.__HS_APK_BGM__ = null;", $utf8NoBom)
}

# 替换 HTML 内超大 JSON 块为两个外链本地脚本，并让 getLockedBaseData 优先读取拆分数据 + 隐藏 APK 内冗余竖屏蒙层
$splitTags = "<script src=`"data-core.js`"></script>`n  <script src=`"data-bgm.js`"></script>`n  <script id=`"hs-trial-baked-json`" type=`"application/json`"></script>"
$apkHtml = [regex]::Replace($html, $jsonPattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($x) $splitTags }, [System.Text.RegularExpressions.RegexOptions]::Singleline)

$oldLoadSnippet = "var jsonEl = document.getElementById('hs-trial-baked-json');"
$newLoadSnippet = "if (window.__HS_APK_CORE__) { raw = Object.assign({}, window.__HS_APK_CORE__, window.__HS_APK_BGM__ ? { bgm: window.__HS_APK_BGM__ } : {}); }`n      var jsonEl = !raw ? document.getElementById('hs-trial-baked-json') : null;"
if (-not $apkHtml.Contains($oldLoadSnippet)) {
  throw "未能匹配到 getLockedBaseData 注入点！"
}
$apkHtml = $apkHtml.Replace($oldLoadSnippet, $newLoadSnippet)

# 在 APK 原生强制横屏壳内，默认忽略竖屏遮罩并隐藏无需点击的全屏按钮
$apkHtml = $apkHtml.Replace(
  '<body class="hs-mobile-edition">',
  '<body class="hs-mobile-edition hs-ignore-portrait hs-apk-native">'
)

$indexPath = Join-Path $assetsDir 'index.html'
[System.IO.File]::WriteAllText($indexPath, $apkHtml, $utf8NoBom)

foreach ($f in @($indexPath, $coreJsPath, $bgmJsPath)) {
  $fi = Get-Item -LiteralPath $f
  Write-Output ("已写入 APK 资源: " + $fi.Name + " (" + [math]::Round($fi.Length / 1MB, 2) + " MB)")
}
