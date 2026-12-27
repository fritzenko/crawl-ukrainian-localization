# Готує до збирання вихідний код Crawl 0.35.0: накладає латку й додає українські файли.
# Спершу:  git clone --recursive --branch 0.35.0 https://github.com/crawl/crawl.git
# Тоді:    tools\prepare.ps1 -Crawl шлях\до\crawl
param([Parameter(Mandatory)][string]$Crawl)
$ErrorActionPreference = 'Stop'
$repo  = Split-Path -Parent $PSScriptRoot
$Crawl = (Resolve-Path -LiteralPath $Crawl).ProviderPath
$patch = Join-Path $repo 'patches\crawl-0.35.0-uk1.patch'
if (-not (Test-Path -LiteralPath (Join-Path $Crawl 'crawl-ref\source\MSVC\crawl-ref.sln'))) { throw "Тут немає вихідного коду Crawl: $Crawl" }
if (Test-Path -LiteralPath (Join-Path $Crawl 'crawl-ref\source\localise.cc')) { throw 'Цей код уже підготовлено. Візьміть чисту копію Crawl 0.35.0.' }

git -C $Crawl apply --whitespace=nowarn $patch
if ($LASTEXITCODE) { throw 'Латка не наклалася. Потрібна чиста копія Crawl саме версії 0.35.0.' }

Copy-Item (Join-Path $repo 'game\*') $Crawl -Recurse -Force
Copy-Item (Join-Path $repo 'translation') $Crawl -Recurse -Force
Copy-Item (Join-Path $repo 'tools\build_release.ps1') $Crawl -Force
Write-Host "Готово. Щоб зібрати гру, запустіть $(Join-Path $Crawl 'build_release.ps1')"
