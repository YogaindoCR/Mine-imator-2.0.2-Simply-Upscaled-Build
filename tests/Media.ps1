param(
	[string]$BuildFolder = (Join-Path $PSScriptRoot "..\build-vs"),
	[string]$DevDirectory = $env:DEV_DIR,
	[string[]]$GraphicsApi = @("d3d", "OpenGL")
)

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$BuildFolder = (Resolve-Path $BuildFolder).Path
if (!$DevDirectory) { throw "DEV_DIR must point to the supplied development libraries." }
$qt = Join-Path $DevDirectory "Qt\5.15.19\install"
$ffmpeg = Join-Path $DevDirectory "FFmpeg\ffmpeg-5.1.10"
$external = Join-Path $repo "CppProject\External\Win64"
$testRoot = Join-Path $BuildFolder "media-validation-$PID"
if (Test-Path $testRoot) { throw "Test directory already exists: $testRoot" }
New-Item -ItemType Directory $testRoot | Out-Null
$vswhere = Join-Path ${env:ProgramFiles(x86)} "Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
$vcvars = Join-Path $vs "VC\Auxiliary\Build\vcvars64.bat"
$response = Join-Path $testRoot "compile.rsp"
$arguments = @(
	"/nologo", "/std:c++17", "/EHsc", "/MT", "/DQT_STATIC", "/DNOMINMAX",
	"/I`"$repo\CppProject`"", "/I`"$qt\include`"", "/I`"$qt\include\QtCore`"", "/I`"$qt\include\QtGui`"", "/I`"$ffmpeg`"",
	"/I`"$repo\CppProject\External\Sources`"",
	"`"$PSScriptRoot\MediaVideo.cpp`"", "`"$repo\CppProject\Asset\Video.cpp`"",
	"/Fe:`"$testRoot\MediaVideo.exe`"", "/link", "/LIBPATH:`"$qt\lib`"", "/LIBPATH:`"$external`"",
	"Qt5Gui.lib", "Qt5Core.lib", "qtpcre2.lib", "qtlibpng.lib", "qtharfbuzz.lib",
	"libavformat.a", "libavcodec.a", "libswscale.a", "libswresample.a", "libavutil.a", "libx264.lib",
	"libssl.lib", "libcrypto.lib", "bcrypt.lib", "crypt32.lib", "secur32.lib",
	"mpr.lib", "userenv.lib", "version.lib", "netapi32.lib", "ws2_32.lib", "advapi32.lib",
	"ole32.lib", "oleaut32.lib", "shell32.lib", "uuid.lib", "user32.lib", "winmm.lib", "gdi32.lib",
	"d3d11.lib", "dxgi.lib", "dxguid.lib", "comdlg32.lib", "imm32.lib", "glu32.lib", "opengl32.lib",
	"mf.lib", "mfplat.lib", "mfuuid.lib", "strmiids.lib", "avrt.lib"
)
Set-Content $response ($arguments -join " ") -Encoding ASCII
& $env:ComSpec /c "call `"$vcvars`" >nul && cd /d `"$testRoot`" && cl @`"$response`""
if ($LASTEXITCODE -ne 0) { throw "Media test compilation failed; see $testRoot" }
& (Join-Path $testRoot "MediaVideo.exe") $testRoot
if ($LASTEXITCODE -ne 0) { throw "Video tests failed; see $testRoot" }

$project = Get-Content (Join-Path $BuildFolder "dev_project\dev_project.miproject") -Raw | ConvertFrom-Json
$project.project.name = "Media validation"
$project.project.video_width = 128
$project.project.video_height = 128
$project.project.tempo = 24
$project.project.timeline.region_start = "null"
$project.project.timeline.region_end = "null"
$project.templates = @(@{
	id = "plane-template"; type = "surface"; name = "Video plane"
	shape = @{ tex = "video-resource"; tex_material = "null"; tex_normal = "null"; face_camera = $false }
})
$project.resources = @(@{ id = "video-resource"; type = "texture"; filename = "video.mov" })
$project.timelines = @(
	@{ id = "camera"; type = "camera"; animated = $true; has_temp = $false; parent = "root"; parent_tree_index = 0
		default_values = @{ POS_X = 0; POS_Y = -80; POS_Z = 0; CAM_FOV = 60 }; keyframes = @{ "0" = @{}; "48" = @{} } },
	@{ id = "plane"; type = "surface"; temp = "plane-template"; has_temp = $true; animated = $true; parent = "root"; parent_tree_index = 1
		video_spatial = $true; audio_radius = 256; audio_falloff = 1; video_start = 0; video_volume = 0.75; video_loop = $true
		default_values = @{ EMISSIVE = 1 }; keyframes = @{ "0" = @{}; "48" = @{} }; backfaces = $true },
	@{ id = "spatial"; type = "audio"; name = "Spatial audio"; has_temp = $false; animated = $true; parent = "root"; parent_tree_index = 2
		audio_spatial = $true; audio_radius = 256; audio_falloff = 1; default_values = @{ POS_X = 32 }; keyframes = @{ "0" = @{}; "48" = @{ POS_X = -32 } } }
)
$projectFile = Join-Path $testRoot "media.miproject"
$project | ConvertTo-Json -Depth 100 | Set-Content $projectFile -Encoding UTF8
Add-Type -AssemblyName System.Drawing
foreach ($graphics in $GraphicsApi) {
	$previousImages = @(Get-ChildItem $testRoot -Recurse -Filter "*.png" | ForEach-Object { $_.FullName })
	Push-Location $BuildFolder
	try {
		$output = & (Join-Path $BuildFolder "Debug\Mine-imator.exe") --test $projectFile --start 0 --end 12 --agent Copilot --gfx $graphics 2>&1
		$exitCode = $LASTEXITCODE
	}
	finally { Pop-Location }
	if ($exitCode -ne 0 -or ($output -join "`n") -match '(?im)(^Error:|runtime error|FATAL)') {
		throw "Headless $graphics validation failed (exit $exitCode): $($output -join "`n"). Check Debug\logs\latest.log."
	}
	$log = Get-Content (Join-Path $BuildFolder "Debug\logs\latest.log") -Raw
	if ($log -match '\[(ERROR|FATAL)\]') { throw "Headless $graphics logged an error: $log" }
	$images = @(Get-ChildItem (Join-Path $testRoot "runs") -Recurse -Filter "*.png" | Where-Object { $_.FullName -notin $previousImages })
	if ($images.Count -ne 39) { throw "Missing rendered frames for ${graphics}: $testRoot" }
	foreach ($renderer in @("quick", "standard", "realistic")) {
		foreach ($frame in 0..12) {
			if (@($images | Where-Object Name -eq "${frame}_${renderer}.png").Count -ne 1) {
				throw "Missing frame $frame, renderer $renderer for $graphics"
			}
		}
	}
	foreach ($image in $images) {
		if ($image.Length -eq 0) { throw "Empty render: $($image.FullName)" }
		$bitmap = [System.Drawing.Bitmap]::FromFile($image.FullName)
		try {
			$pixel = $bitmap.GetPixel([int]($bitmap.Width / 2), [int]($bitmap.Height * 0.4))
			if ([Math]::Max($pixel.R, [Math]::Max($pixel.G, $pixel.B)) -lt 20) { throw "Black video plane render: $($image.FullName)" }
			if ($image.Name -match '^0_' -and $pixel.R -le $pixel.G + 20) { throw "Expected red first video frame: $($image.FullName)" }
			if ($image.Name -match '^12_' -and $pixel.G -le $pixel.R + 20) { throw "Expected green video frame at 0.5 seconds: $($image.FullName)" }
		}
		finally { $bitmap.Dispose() }
	}
	Write-Output "PASS: $graphics headless rendering, all renderers, frames 0-12"
}
Remove-Item -LiteralPath $testRoot -Recurse -Force
