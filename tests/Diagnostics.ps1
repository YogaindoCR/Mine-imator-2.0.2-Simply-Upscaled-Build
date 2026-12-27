param(
	[string]$Executable = (Join-Path $PSScriptRoot "..\build-vs\Debug\Mine-imator.exe")
)

$ErrorActionPreference = "Stop"
$Executable = (Resolve-Path $Executable).Path
$testRoot = Join-Path (Split-Path $Executable -Parent) "DiagnosticsTest-$PID"
$testPassed = $false
if (Test-Path $testRoot) {
	throw "Test directory already exists: $testRoot"
}

New-Item -ItemType Directory -Path $testRoot | Out-Null
$testExecutable = Join-Path $testRoot "Mine-imator.exe"
Copy-Item $Executable $testExecutable
$pdb = [System.IO.Path]::ChangeExtension($Executable, ".pdb")
if (Test-Path $pdb) {
	Copy-Item $pdb (Join-Path $testRoot "Mine-imator.pdb")
}

function Invoke-DiagnosticsScenario([string[]]$Arguments, [int]$ExpectedExitCode = 0) {
	$previousErrorActionPreference = $ErrorActionPreference
	try {
		$ErrorActionPreference = "Continue"
		$output = & $testExecutable @Arguments 2>&1
		$exitCode = $LASTEXITCODE
	}
	finally {
		$ErrorActionPreference = $previousErrorActionPreference
	}
	if ($ExpectedExitCode -ge 0 -and $exitCode -ne $ExpectedExitCode) {
		throw "Command '$($Arguments -join ' ')' returned $exitCode instead of $ExpectedExitCode. Output: $($output -join [Environment]::NewLine)"
	}
	if ($ExpectedExitCode -lt 0 -and $exitCode -eq 0) {
		throw "Command '$($Arguments -join ' ')' unexpectedly succeeded."
	}
	return $exitCode
}

function Assert-FileContains([string]$Path, [string]$Text) {
	if (!(Test-Path $Path)) {
		throw "Expected file was not created: $Path"
	}
	if (!(Get-Content $Path -Raw).Contains($Text)) {
		throw "Expected '$Text' in $Path"
	}
}

function Assert-SourceLine([string]$Path) {
	if (!(Test-Path $Path)) {
		throw "Expected file was not created: $Path"
	}
	$contents = Get-Content $Path -Raw
	if (!$contents.Contains("Stack trace:") -and !$contents.Contains("Throw-site stack trace:")) {
		throw "Expected a stack trace in $Path"
	}
	if ($contents -notmatch '(?i)\.cpp:\d+') {
		throw "Expected a source file and line number in $Path"
	}
}

try {
	$logDirectory = Join-Path $testRoot "logs"
	$crashDirectory = Join-Path $testRoot "crash reports"
	$latestLog = Join-Path $logDirectory "latest.log"

	Invoke-DiagnosticsScenario @("--diagnostics-test", "clean")
	Assert-FileContains $latestLog "Diagnostics test: clean"
	if ((Get-Content $latestLog -Raw).Contains("Diagnostics verbose logging test entry")) {
		throw "Debug entries should be suppressed unless verbose logging is enabled."
	}

	Invoke-DiagnosticsScenario @("--diagnostics-test", "log-verbosity")
	$defaultLog = Get-Content $latestLog -Raw
	if ($defaultLog.Contains("Routine diagnostics log test entry")) {
		throw "Routine GML log messages should be suppressed by default."
	}
	if (!$defaultLog.Contains("Warning: diagnostics warning test entry") -or
		!$defaultLog.Contains("Test frame: diagnostics summary test entry") -or
		!$defaultLog.Contains("Error: diagnostics error test entry")) {
		throw "Warnings, errors, and headless test summaries should remain visible."
	}
	Invoke-DiagnosticsScenario @("--verbose-logs", "--diagnostics-test", "log-verbosity")
	Assert-FileContains $latestLog "Routine diagnostics log test entry"

	Invoke-DiagnosticsScenario @("--verbose-logs", "--diagnostics-test", "clean")
	Assert-FileContains $latestLog "Diagnostics verbose logging test entry"

	Invoke-DiagnosticsScenario @("--gfx", "invalid") 1
	$startupReport = Get-ChildItem $crashDirectory -Filter "crash-*.txt" | Where-Object { (Get-Content $_.FullName -Raw).Contains("Unknown graphics API") } | Select-Object -First 1
	if (!$startupReport) {
		throw "Startup failure did not produce a report containing its reason."
	}
	$startupLog = [System.IO.File]::ReadAllText($latestLog)
	if ([regex]::Matches($startupLog, [regex]::Escape("Unknown graphics API")).Count -ne 1) {
		throw "Fatal startup reason should be logged once, without duplicates."
	}
	Assert-FileContains $startupReport.FullName "Operating system:"
	Assert-FileContains $startupReport.FullName "Log file:"
	Assert-FileContains $startupReport.FullName "Throw-site stack trace:"
	Assert-SourceLine $startupReport.FullName

	Invoke-DiagnosticsScenario @("--diagnostics-test", "uncaught-exception") -1
	$exceptionReport = Get-ChildItem $crashDirectory -Filter "crash-*.txt" | Where-Object { (Get-Content $_.FullName -Raw).Contains("Mine-imator diagnostics test exception") } | Select-Object -First 1
	if (!$exceptionReport) {
		throw "Uncaught C++ exception did not produce an actionable report."
	}
	Assert-FileContains $exceptionReport.FullName "Throw-site stack trace:"
	Assert-SourceLine $exceptionReport.FullName

	Invoke-DiagnosticsScenario @("--diagnostics-test", "native-crash") -1
	$nativeReport = Get-ChildItem $crashDirectory -Filter "crash-*.txt" | Where-Object { (Get-Content $_.FullName -Raw).Contains("Exception code: 0xE0424242") } | Select-Object -First 1
	if (!$nativeReport) {
		throw "Native exception did not produce a report with its exception code."
	}
	Assert-FileContains $nativeReport.FullName "System:"
	Assert-FileContains $nativeReport.FullName "Stack trace:"
	Assert-SourceLine $nativeReport.FullName
	$dumpPathLine = Get-Content $nativeReport.FullName | Where-Object { $_ -like "Minidump: *" } | Select-Object -First 1
	$dumpPath = $dumpPathLine.Substring("Minidump: ".Length)
	if (!(Test-Path $dumpPath) -or (Get-Item $dumpPath).Length -eq 0) {
		throw "Native crash report did not include a non-empty minidump."
	}

	Invoke-DiagnosticsScenario @("--diagnostics-test", "stack-overflow") -1
	$stackOverflowReport = Get-ChildItem $crashDirectory -Filter "crash-*.txt" | Where-Object { (Get-Content $_.FullName -Raw).Contains("Exception: Stack overflow") } | Select-Object -First 1
	if (!$stackOverflowReport) {
		throw "Stack overflow did not produce a native crash report."
	}
	Assert-FileContains $stackOverflowReport.FullName "Stack trace:"
	Assert-SourceLine $stackOverflowReport.FullName

	$holder = Start-Process -FilePath $testExecutable -ArgumentList @("--diagnostics-test", "lock-hold") -PassThru -NoNewWindow
	try {
		$lockDeadline = [DateTime]::UtcNow.AddSeconds(10)
		$lockLogContents = ""
		while ([DateTime]::UtcNow -lt $lockDeadline) {
			if (Test-Path $latestLog) {
				$lockLogContents = [System.IO.File]::ReadAllText($latestLog)
				if ($lockLogContents.Contains("Diagnostics test: lock-hold")) {
					break
				}
			}
			Start-Sleep -Milliseconds 50
		}
		if (!$lockLogContents.Contains("Diagnostics test: lock-hold")) {
			throw "The lock holder did not start writing its log."
		}
		$null = Invoke-DiagnosticsScenario @("--diagnostics-test", "clean")
		$holder.WaitForExit()
	}
	finally {
		if (!$holder.HasExited) {
			$holder.Kill()
			$holder.WaitForExit()
		}
	}
	Assert-FileContains $latestLog "Diagnostics test: lock-hold"
	$sessionLog = Get-ChildItem $logDirectory -Filter "session-*.log" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
	if (!$sessionLog) {
		throw "Concurrent instance did not use an isolated session log."
	}
	Assert-FileContains $sessionLog.FullName "Diagnostics test: clean"

	for ($index = 0; $index -lt 7; $index++) {
		Invoke-DiagnosticsScenario @("--diagnostics-test", "clean")
	}
	for ($index = 1; $index -le 5; $index++) {
		if (!(Test-Path (Join-Path $logDirectory "previous-$index.log"))) {
			throw "Missing rotated log previous-$index.log"
		}
	}
	if ((Get-ChildItem $logDirectory -Filter "previous-*.log").Count -ne 5) {
		throw "Log rotation should retain exactly five previous logs."
	}

	Write-Output "Diagnostics integration tests passed."
	$testPassed = $true
}
finally {
	if ($testPassed) {
		Remove-Item $testRoot -Recurse -Force
	}
	else {
		Write-Warning "Diagnostics test artifacts retained at $testRoot"
	}
}