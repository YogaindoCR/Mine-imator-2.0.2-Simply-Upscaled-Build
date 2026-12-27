param(
	[string]$Executable = (Join-Path $PSScriptRoot "..\CppGen\Win64\CppGen.exe"),
	[string]$GmlSpec = (Join-Path $PSScriptRoot "..\CppGen\gml.json")
)

$ErrorActionPreference = "Stop"
$Executable = (Resolve-Path $Executable).Path
$GmlSpec = (Resolve-Path $GmlSpec).Path
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("CppGenTypeInference-" + [guid]::NewGuid())

function Write-TestFile([string]$Path, [string]$Contents) {
	[System.IO.File]::WriteAllText($Path, $Contents)
}

function Invoke-Converter([bool]$Clean) {
	$arguments = @($testRoot, $GmlSpec)
	if ($Clean) {
		$arguments += "--clean"
	}
	$output = & $Executable @arguments 2>&1
	if ($LASTEXITCODE -ne 0) {
		throw "CppGen failed: $($output -join [Environment]::NewLine)"
	}
	return ($output -join [Environment]::NewLine)
}

function Assert-Type([string]$Code, [string]$Type, [string]$Name) {
	$pattern = "(?m)^\s*$Type\s+[^;`r`n]*\b$Name\b"
	if ($Code -notmatch $pattern) {
		$matches = ($Code -split "`n" | Where-Object { $_ -match "\b$Name\b" }) -join "`n"
		throw "Expected $Name to have type $Type ($phase). Matching lines:`n$matches"
	}
}

try {
	$directories = @(
		"GmProject\sprites", "GmProject\shaders", "GmProject\objects\app",
		"GmProject\scripts\fixture", "GmProject\scripts\fixture_vec", "GmProject\scripts\fixture_mixed",
		"GmProject\scripts\value_get_real", "GmProject\scripts\value_get_string",
		"CppProject\Generated", "CppGen\Sources"
	)
	foreach ($directory in $directories) {
		New-Item -ItemType Directory -Force -Path (Join-Path $testRoot $directory) | Out-Null
	}
	Write-TestFile (Join-Path $testRoot "GmProject\fixture.yyp") "{}"
	Write-TestFile (Join-Path $testRoot "GmProject\objects\app\Create_0.gml") "fixture();"
	$metadata = '{"parent":{"path":"folders/Scripts.yy"}}'
	Write-TestFile (Join-Path $testRoot "GmProject\scripts\fixture\fixture.yy") $metadata
	Write-TestFile (Join-Path $testRoot "GmProject\scripts\fixture_vec\fixture_vec.yy") $metadata
	Write-TestFile (Join-Path $testRoot "GmProject\scripts\fixture_mixed\fixture_mixed.yy") $metadata
	foreach ($helper in @("value_get_real", "value_get_string")) {
		Copy-Item (Join-Path $PSScriptRoot "..\GmProject\scripts\$helper\$helper.gml") (Join-Path $testRoot "GmProject\scripts\$helper\$helper.gml")
		Write-TestFile (Join-Path $testRoot "GmProject\scripts\$helper\$helper.yy") $metadata
	}
	Write-TestFile (Join-Path $testRoot "GmProject\scripts\fixture_vec\fixture_vec.gml") @'
/// CppSeparate VecType fixture_vec()
function fixture_vec()
{
	return [1, 2, 3];
}
'@
	Write-TestFile (Join-Path $testRoot "GmProject\scripts\fixture_mixed\fixture_mixed.gml") @'
function fixture_mixed()
{
	if (random(1))
		return [1];
	return fixture_vec();
}
'@
	$fixture = @'
function fixture()
{
	#macro X 0
	#macro null noone
	var source = [1, 2];
	var destination = [3];
	array_copy(destination, 0, source, 0, 1);
	array_equals(destination, source);
	var needle = 1;
	array_contains(source, needle);
	array_shift(destination);

	var mixed = [1];
	array_equals(mixed, source);
	mixed = fixture_vec();

	var vector = fixture_vec();
	array_equals(vector, source);

	var propagated = fixture_mixed();
	array_equals(propagated, source);

	var dynamic = [1];
	dynamic = "text";
	array_equals(dynamic, source);

	var maybe = [1];
	maybe = undefined;
	array_equals(maybe, source);

	var knownstring = value_get_string(undefined);
	var explicitstring = value_get_string(undefined, "fallback");
	var dynamicdefault = value_get_string(undefined, null);
	var knownreal = value_get_real(1.5, 0);
	var knownint = value_get_real(1, 0);
	var knownbool = value_get_real(true, 0);
	var nullreal = value_get_real("null", 0);
	var defaultreal = value_get_real(undefined);
	var fallback = "text";
	var latestring = value_get_string(undefined, fallback);
	fallback = null;
	var number = 1.5;
	var latereal = value_get_real(number, "fallback");
	number = "text";

	var missing = [];
	var early = missing[0];
	missing[0] = 42;
	var coordinate;
	var component = coordinate[X];
	var maybecoordinate;
	var dynamiccomponent = maybecoordinate[X];
	maybecoordinate = [];
}
'@
	$fixturePath = Join-Path $testRoot "GmProject\scripts\fixture\fixture.gml"
	Write-TestFile $fixturePath $fixture

	$phase = "clean resolve"
	$output = Invoke-Converter $true
	$code = (Get-ChildItem (Join-Path $testRoot "CppProject\Generated") -Filter "Scripts*.cpp" |
		ForEach-Object { Get-Content $_.FullName -Raw }) -join "`n"
	Assert-Type $code "ArrType" "source"
	Assert-Type $code "ArrType" "destination"
	Assert-Type $code "VarType" "needle"
	Assert-Type $code "VarType" "mixed"
	Assert-Type $code "VarType" "vector"
	Assert-Type $code "VarType" "propagated"
	Assert-Type $code "VarType" "dynamic"
	Assert-Type $code "VarType" "maybe"
	Assert-Type $code "StringType" "knownstring"
	Assert-Type $code "StringType" "explicitstring"
	Assert-Type $code "VarType" "dynamicdefault"
	Assert-Type $code "RealType" "knownreal"
	Assert-Type $code "IntType" "knownint"
	Assert-Type $code "BoolType" "knownbool"
	Assert-Type $code "VarType" "nullreal"
	Assert-Type $code "VarType" "defaultreal"
	Assert-Type $code "VarType" "latestring"
	Assert-Type $code "VarType" "latereal"
	Assert-Type $code "VarType" "early"
	Assert-Type $code "RealType" "component"
	Assert-Type $code "VarType" "dynamiccomponent"

	$output = Invoke-Converter $false
	if ($output -notmatch "Loaded resolved classes and types from cache") {
		throw "Expected the resolver cache to load"
	}

	$phase = "hot reload"
	Write-TestFile $fixturePath ($fixture + "`n// Hot reload`n")
	$output = Invoke-Converter $false
	if ($output -notmatch "Hot reloaded") {
		throw "Expected the modified fixture to hot reload"
	}
	$code = (Get-ChildItem (Join-Path $testRoot "CppProject\Generated") -Filter "Scripts*.cpp" |
		ForEach-Object { Get-Content $_.FullName -Raw }) -join "`n"
	Assert-Type $code "ArrType" "source"
	Assert-Type $code "ArrType" "destination"
	Assert-Type $code "VarType" "needle"
	Assert-Type $code "VarType" "mixed"
	Assert-Type $code "VarType" "vector"
	Assert-Type $code "VarType" "propagated"
	Assert-Type $code "VarType" "dynamic"
	Assert-Type $code "VarType" "maybe"
	Assert-Type $code "StringType" "knownstring"
	Assert-Type $code "StringType" "explicitstring"
	Assert-Type $code "VarType" "dynamicdefault"
	Assert-Type $code "RealType" "knownreal"
	Assert-Type $code "IntType" "knownint"
	Assert-Type $code "BoolType" "knownbool"
	Assert-Type $code "VarType" "nullreal"
	Assert-Type $code "VarType" "defaultreal"
	Assert-Type $code "VarType" "latestring"
	Assert-Type $code "VarType" "latereal"
	Assert-Type $code "VarType" "early"
	Assert-Type $code "RealType" "component"
	Assert-Type $code "VarType" "dynamiccomponent"
	Write-Output "CppGen type inference tests passed"
}
finally {
	if (Test-Path -LiteralPath $testRoot) {
		Remove-Item -LiteralPath $testRoot -Recurse -Force
	}
}
