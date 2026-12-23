# Run on a clean Windows test user from the source root, after release.sh --with-tests.
# Commands are grouped so a failing assertion cannot advance to the next test.
& {
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$versionNow = (Get-Content VERSION -Raw).Trim()
$release = Get-Item 'dist\PUNCHCARD-66-Setup-x86_64.exe'
if ($release.VersionInfo.ProductVersion -ne $versionNow) {throw 'Wrong installer version'}
$setup = Join-Path $root 'build\test-setup.exe'
$zip = Join-Path $root 'dist\PUNCHCARD-66-Windows-x86_64.zip'
$old = Join-Path $root 'build\previous-setup.exe'
$reg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\PC66Verification'
$target = Join-Path $root 'build\Lifecycle-test'
$save = Join-Path $target 'userdata\campaign.sav'
$settings = Join-Path $target 'userdata\settings.cfg'
$flag = Join-Path $target 'portable.flag'
$start = Join-Path ([Environment]::GetFolderPath('Programs')) "PC66 Verification.lnk"
$desk = Join-Path ([Environment]::GetFolderPath('Desktop')) "PC66 Verification.lnk"
$lab = Join-Path $root ("validation-" + [guid]::NewGuid().ToString('N'))
$work = Join-Path $lab 'empty cwd'
$portable = Join-Path $lab 'Portable copy\Punchcard66'
$exe = 'punchcard66.exe'
function Check($condition, $message) {
  if (-not $condition) { throw $message }
}
function RunSetup($program, $options, $expected = 0) {
  $p = Start-Process -FilePath $program -ArgumentList $options -WorkingDirectory $work -PassThru
  Check ($p.WaitForExit(120000)) "Timed out running $program"
  Check ($p.ExitCode -eq $expected) "Unexpected setup exit code $($p.ExitCode) for $program"
}
function Smoke($path, $label, $option = '--smoke') {
  $si = New-Object System.Diagnostics.ProcessStartInfo
  $si.FileName = Join-Path $path $exe
  $si.WorkingDirectory = $work
  $si.Arguments = $option
  $si.UseShellExecute = $false
  $si.RedirectStandardOutput = $true
  $si.RedirectStandardError = $true
  $si.EnvironmentVariables['PATH'] = "$env:SystemRoot\System32;$env:SystemRoot"
  $si.EnvironmentVariables['SDL_VIDEO_DRIVER'] = 'dummy'
  $si.EnvironmentVariables['SDL_RENDER_DRIVER'] = 'software'
  $si.EnvironmentVariables['SDL_AUDIO_DRIVER'] = 'dummy'
  # The 101-tick Music Hall route can finish in under two seconds.
  # Capture a complete live snapshot before the process exits.
  $bundled = @(Get-ChildItem -LiteralPath $path -Filter '*.dll')
  $p = [Diagnostics.Process]::Start($si)
  $modules = @()
  for ($attempt = 0; $attempt -lt 40; $attempt++) {
    if ($p.WaitForExit(50)) { break }
    $p.Refresh()
    $modules = @($p.Modules | ForEach-Object { $_.FileName })
    if (-not ($bundled | Where-Object { $modules -notcontains $_.FullName })) { break }
  }
  Check ($p.WaitForExit(45000)) "Launch timed out in $path"
  $out = $p.StandardOutput.ReadToEnd().Trim()
  $err = $p.StandardError.ReadToEnd()
  $expectedOutput = 'ticks 451.*audio packets [1-9]'
  if ($option -eq '--phosphor-smoke') { $expectedOutput = '(?s)PASS Display Lab.*ticks 331.*audio packets [1-9]' }
  if ($option -eq '--music-smoke') { $expectedOutput = '(?s)PASS Music Hall.*ticks 101.*audio packets [1-9]' }
  if ($option -eq '--logic-smoke') { $expectedOutput = '(?s)PASS scaled Workbench.*PASS paper desk.*ticks 256.*audio packets [1-9]' }
  if ($option -eq '--designer-smoke') { $expectedOutput = '(?s)PASS designer window.*ticks 181.*audio packets [1-9]' }
  Check (($p.ExitCode -eq 0) -and ($out -match $expectedOutput)) "Game failed in $path. $out $err"
  foreach ($dll in $bundled) {
    Check ($modules -contains $dll.FullName) "Runtime module missing from $path - $($dll.Name)"
  }
  Check (-not ($modules -match '\\msys64\\')) 'A development DLL was loaded'
  Write-Output "PASS $label, clean PATH, local DLLs. $out"
}
function Registered($version, $desktop) {
  $meta = Get-ItemProperty -LiteralPath $reg
  Check (($meta.DisplayName -eq "PC66 Verification") -and ($meta.DisplayVersion -eq $version)) 'Installed Apps version or name is wrong'
  Check ($meta.InstallLocation -eq $target) 'Unexpected install directory'
  Check ($meta.QuietUninstallString -eq ('"' + $target + '\Uninstall.exe" /S')) 'Silent removal is not registered'
  $file = Join-Path $target $exe
  Check ((Get-Item -LiteralPath $file).VersionInfo.FileVersion -eq $version) 'Executable version is wrong'
  $shell = New-Object -ComObject WScript.Shell
  Check ((Test-Path -LiteralPath $start) -and ($shell.CreateShortcut($start).TargetPath -eq $file)) 'Start menu target is wrong'
  Check ((Test-Path -LiteralPath $desk) -eq $desktop) 'Desktop shortcut state is wrong'
  if ($desktop) { Check ($shell.CreateShortcut($desk).TargetPath -eq $file) 'Desktop target is wrong' }
  if ($saveHash) {
    Check ((Get-FileHash -LiteralPath $save).Hash -eq $saveHash) 'Player save was changed'
    Check ((Get-FileHash -LiteralPath $settings).Hash -eq $prefsHash) 'Settings were changed'
  } else { Check (-not (Test-Path $flag)) 'Final install unexpectedly enables portable mode' }
  Write-Output "PASS Installed Apps, version $version, shortcuts, unchanged save"
}
function Payload($path) {
  foreach ($f in Get-ChildItem -LiteralPath $portable -File -Recurse) {
    $name = $f.FullName.Substring($portable.Length+1)
    $copy = Join-Path $path $name
    Check ((Get-FileHash -LiteralPath $copy).Hash -eq (Get-FileHash -LiteralPath $f.FullName).Hash) "Payload mismatch $name"
  }
}
foreach ($item in @($target,$reg,$start,$desk,$save)) {
  Check (-not (Test-Path -LiteralPath $item)) "Clean profile required. Refusing to touch $item"
}
New-Item -ItemType Directory -Path $work | Out-Null
Expand-Archive -LiteralPath $zip -DestinationPath (Split-Path $portable)
Smoke $portable 'Extracted ZIP'
foreach ($notice in @('LICENSE','NOTICE','THIRD-PARTY.md','Licenses\SDL3.txt','Licenses\NSIS.txt')) {
  Check (Test-Path -LiteralPath (Join-Path $portable $notice)) "Missing notice $notice"
}
Check (-not (Test-Path (Join-Path $portable 'portable.flag'))) 'ZIP unexpectedly enables portable mode'
  Check (-not (Test-Path (Join-Path $portable 'userdata'))) 'Unexpected embedded saves'
  RunSetup $old '/S /DESKTOP=1'
  Check (-not (Test-Path $flag)) 'Installer unexpectedly enables portable mode'
  New-Item -ItemType File -Path $flag | Out-Null
  New-Item -ItemType Directory -Path (Split-Path $save) | Out-Null
  Copy-Item -LiteralPath (Join-Path $root 'build\controller-profile\campaign.sav') -Destination $save
  Copy-Item -LiteralPath (Join-Path $root 'build\controller-profile\settings.cfg') -Destination $settings
  $saveHash = (Get-FileHash -LiteralPath $save).Hash
  $prefsHash = (Get-FileHash -LiteralPath $settings).Hash
  Registered '0.9.0' $true
  $upgrade = Join-Path $root 'build\upgrade-setup.exe'
  if (Test-Path -LiteralPath $upgrade) {
    RunSetup $upgrade '/S'
    Registered '1.0.0' $true
    Smoke $target 'Released v1.0.0 payload' '--smoke-portable'
  }
  $previous110 = Join-Path $root 'build\upgrade110.exe'
  $legacy = Join-Path $target 'userdata\decks'
  $fixtures = @(Get-ChildItem -LiteralPath (Join-Path $root 'tests\v110') -File -Filter '*.txt')
  if (Test-Path -LiteralPath $previous110) {
    RunSetup $previous110 '/S'
    Registered '1.1.0' $true
    New-Item -ItemType Directory -Path $legacy | Out-Null
    foreach ($f in $fixtures) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $legacy $f.BaseName) }
    RunSetup (Join-Path $target $exe) '--check-upgrade'
    Smoke $target 'Released v1.1.0 payload' '--smoke-portable'
  }
  $previous120 = Join-Path $root 'build\upgrade120.exe'
  $v120 = @(Get-ChildItem -LiteralPath (Join-Path $root 'tests\v120') -File -Filter '*.txt')
  if (Test-Path -LiteralPath $previous120) {
    RunSetup $previous120 '/S'
    Registered '1.2.0' $true
    if (-not (Test-Path -LiteralPath $legacy)) {
      New-Item -ItemType Directory -Path $legacy | Out-Null
      foreach ($f in $fixtures) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $legacy $f.BaseName) }
    }
    foreach ($f in $v120) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $legacy $f.BaseName) }
    RunSetup (Join-Path $target $exe) '--check-upgrade'
    Smoke $target 'Released v1.2.0 payload' '--smoke-portable'
    $fixtures += $v120
  }
  $previous130 = Join-Path $root 'build\upgrade130.exe'
  if (Test-Path -LiteralPath $previous130) {
    RunSetup $previous130 '/S'
    Registered '1.3.0' $true
    if (-not (Test-Path -LiteralPath $legacy)) {
      New-Item -ItemType Directory -Path $legacy | Out-Null
      foreach ($f in $fixtures) { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $legacy $f.BaseName) }
    }
    $screen = Join-Path $target 'userdata\display.cfg'
    $displaySource = Join-Path $root 'tests\v130\display.cfg.txt'
    Copy-Item -LiteralPath $displaySource -Destination $screen
    $world = Get-Item 'tests\v130\facilities.p66deck.txt'
    Copy-Item -LiteralPath $world.FullName -Destination (Join-Path $legacy $world.BaseName)
    $fixtures += $world
    RunSetup (Join-Path $target $exe) '--check-upgrade'
    Smoke $target 'Released v1.3.0 payload' '--smoke-portable'
  }
  $previous140 = Join-Path $root 'build\upgrade140.exe'
  if (Test-Path -LiteralPath $previous140) {
    RunSetup $previous140 '/S'
    Registered '1.4.0' $true
    $phosphor = Join-Path $target 'userdata\phosphor.cfg'
    $labFixture = Join-Path $root 'tests\v140\phosphor.cfg.txt'
    Copy-Item -LiteralPath $labFixture -Destination $phosphor
    Smoke $target 'Released v1.4.0 payload' '--smoke-portable'
  }
  $previous150 = Join-Path $root 'build\upgrade150.exe'
  if (Test-Path -LiteralPath $previous150) {
    RunSetup $previous150 '/S'
    Registered '1.5.0' $true
    Smoke $target 'Released v1.5.0 payload' '--smoke-portable'
  }
  $previous160 = Join-Path $root 'build\upgrade160.exe'
  if (Test-Path -LiteralPath $previous160) {
    RunSetup $previous160 '/S'
    Registered '1.6.0' $true
    Smoke $target 'Released v1.6.0 payload' '--smoke-portable'
  }
  $previous170 = Join-Path $root 'build\upgrade170.exe'
  if (Test-Path -LiteralPath $previous170) {
    RunSetup $previous170 '/S'
    Registered '1.7.0' $true
    Smoke $target 'Released v1.7.0 payload' '--smoke-portable'
  }
  $marker = Join-Path $target 'unrelated-test.txt'
  $other = Join-Path $target 'Licenses\unrelated-test.txt'
  foreach ($item in @($marker,$other)) { [IO.File]::WriteAllText($item,'must survive') }
  RunSetup $setup '/S'
  Registered $versionNow $true
  Payload $target
  Smoke $target 'Upgraded installation with synthetic portable data' '--smoke-portable'
  $bay = Join-Path $target 'userdata\decks\slot-01.p66'
  if (-not ((Test-Path -LiteralPath $previous110) -or (Test-Path -LiteralPath $previous120) -or (Test-Path -LiteralPath $previous130))) {
    New-Item -ItemType Directory -Path (Split-Path $bay) | Out-Null
    Copy-Item -LiteralPath (Join-Path $root 'build\slot-01.p66') -Destination $bay
  }
  Check ((Get-FileHash $bay).Hash -eq (Get-FileHash (Join-Path $root 'build\slot-01.p66')).Hash) 'Upgrade changed the bay'
  $bayHash = (Get-FileHash -LiteralPath $bay).Hash
  Smoke $target 'Deck Designer scaled pointer and playtest' '--designer-smoke'
  Smoke $target 'Display Lab' '--phosphor-smoke'
  Smoke $target 'Music Hall stereo' '--music-smoke'
  Smoke $target 'Workbench loop' '--logic-smoke'
  RunSetup $old '/S' 5
  Registered $versionNow $true
  Write-Output 'PASS accidental downgrade refused'
  RunSetup $setup '/S /DESKTOP=0'
  Registered $versionNow $false
  RunSetup $setup '/S /DESKTOP=1'
  Registered $versionNow $true
  Payload $target
  RunSetup (Join-Path $target $exe) '--check-upgrade'
  Check ((Get-FileHash -LiteralPath $bay).Hash -eq $bayHash) 'Reinstall changed the bay'
  Write-Output 'PASS same-version reinstall and desktop shortcut choices'
  RunSetup (Join-Path $target 'Uninstall.exe') '/S'
  for ($i=0; $i -lt 120 -and (Test-Path (Join-Path $target 'Uninstall.exe')); $i++) { Start-Sleep -Milliseconds 250 }
  foreach ($item in @($reg,$desk,$start)) { Check (-not (Test-Path -LiteralPath $item)) "Still present after uninstall - $item" }
  foreach ($item in @($marker,$other)) { Check ([IO.File]::ReadAllText($item) -eq 'must survive') "Unrelated file changed - $item" }
  Check ((Get-FileHash -LiteralPath $save).Hash -eq $saveHash) 'Uninstall lost player progress'
  Check ((Get-FileHash -LiteralPath $bay).Hash -eq $bayHash) 'Uninstall lost user content'
  if ((Test-Path -LiteralPath $previous110) -or (Test-Path -LiteralPath $previous120) -or (Test-Path -LiteralPath $previous130)) {
    foreach ($f in $fixtures) {
      $legacyFile = Join-Path $legacy $f.BaseName
      Check ((Get-FileHash $legacyFile).Hash -eq (Get-FileHash $f.FullName).Hash) 'Legacy creation changed'
      if ($legacyFile -ne $bay) { [IO.File]::Delete($legacyFile) }
    }
    Write-Output 'PASS Windows 1.1.0 bay, deck, recording and grid settings'
    if (Test-Path -LiteralPath $previous120) { Write-Output 'PASS Windows 1.2.0 circuit and deck retention' }
  }
  if (Test-Path -LiteralPath $previous130) {
    Check ((Get-FileHash $screen).Hash -eq (Get-FileHash $displaySource).Hash) 'Lost display settings'
    [IO.File]::Delete($screen)
    Write-Output 'PASS Windows 1.3.0 display, deck and recording retention'
  }
  if (Test-Path -LiteralPath $previous140) {
    Check ((Get-FileHash $phosphor).Hash -eq (Get-FileHash $labFixture).Hash) 'Lost monitor profiles'
    [IO.File]::Delete($phosphor)
    Write-Output 'PASS Windows 1.4.0 monitor retention'
  }
  [IO.File]::Delete($bay)
  [IO.Directory]::Delete((Split-Path $bay))
  Write-Output 'PASS user bay and verified run survived reinstall and uninstall'
  Check (@(Get-ChildItem -LiteralPath $target -File -Recurse -Force).Count -eq 5) 'Owned files remain after uninstall'
  Write-Output 'PASS uninstall removed files, links and registration, keeping unrelated files and save'
  foreach ($item in @($marker,$other)) { [IO.File]::Delete($item) }
  Check ((Get-FileHash -LiteralPath $settings).Hash -eq $prefsHash) 'Uninstall lost settings'
  Check (Test-Path -LiteralPath $flag) 'Uninstall lost the portable flag'
  foreach ($item in @($save,$settings,$flag)) { [IO.File]::Delete($item) }
  [IO.Directory]::Delete((Split-Path $save))
  [IO.Directory]::Delete((Join-Path $target 'Licenses'))
  [IO.Directory]::Delete($target)
Write-Output 'PASS all Windows release checks'
}
