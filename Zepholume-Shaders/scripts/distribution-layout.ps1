function Test-ZephDistributionPath([string]$Path, [bool]$Directory) {
    if ($Directory) { return $Path -cmatch '\Ashaders(?:/(?:lib|lang|world-1|world0|world1))?\z' }
    return $Path -cmatch '\A(?:LICENSE|NOTICE|README\.md|CHANGELOG\.md|THIRD_PARTY_NOTICES\.md|shaders/(?:(?:world(?:-1|0|1)/)?gbuffers_[a-z0-9_]+\.(?:vsh|fsh)|lib/[a-z0-9_]+\.glsl|lang/[a-z]{2}_[A-Z]{2}\.lang|(?:block|shaders)\.properties))\z'
}

function Assert-ZephDistributionTree([string]$Directory) {
    $directoryItem = Get-Item -LiteralPath $Directory -Force
    if (-not $directoryItem.PSIsContainer -or ($directoryItem.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Expected a regular distribution directory: $Directory"
    }
    foreach ($item in Get-ChildItem -LiteralPath $Directory -Force) {
        $relative = [IO.Path]::GetRelativePath($Directory, $item.FullName).Replace('\','/')
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
            -not (Test-ZephDistributionPath $relative $item.PSIsContainer)) {
            throw "Unexpected distribution path or link: $relative"
        }
        if (-not $item.PSIsContainer) { continue }
        foreach ($child in Get-ChildItem -LiteralPath $item.FullName -Recurse -Force) {
            $relative = [IO.Path]::GetRelativePath($Directory, $child.FullName).Replace('\','/')
            if (($child.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
                -not (Test-ZephDistributionPath $relative $child.PSIsContainer)) {
                throw "Unexpected distribution path or link: $relative"
            }
        }
    }
}

function Assert-ZephZipLayout($Archive, [Collections.Generic.List[string]]$Errors) {
    $names = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::OrdinalIgnoreCase)
    $kinds = [Collections.Generic.Dictionary[string,bool]]::new([StringComparer]::Ordinal)
    $entries = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $bytes = 0L
    foreach ($entry in $Archive.Entries) {
        $name = $entry.FullName
        if (-not $entries.Add($name)) { $Errors.Add("ZIP contains duplicate entry: $name") }
        if ($name.Contains('\')) { $Errors.Add("ZIP contains backslash path: $name"); continue }
        if ($name -match '(^|/)\.\.?(/|$)|^/|^[A-Za-z]:|//') {
            $Errors.Add("ZIP contains traversal or absolute path: $name")
            continue
        }
        $directory = $name.EndsWith('/')
        $parts = $name.TrimEnd('/').Split('/')
        for ($i = 1; $i -le $parts.Count; $i++) {
            $part = $parts[0..($i - 1)] -join '/'
            $isDirectory = $directory -or $i -lt $parts.Count
            if ($names.ContainsKey($part) -and $names[$part] -cne $part) {
                $Errors.Add("ZIP contains case-insensitive path collision: $($names[$part]) and $part")
            }
            $names[$part] = $part
            if ($kinds.ContainsKey($part) -and $kinds[$part] -ne $isDirectory) {
                $Errors.Add("ZIP contains conflicting file and directory entries: $part")
            }
            $kinds[$part] = $isDirectory
        }
        if (-not (Test-ZephDistributionPath $name.TrimEnd('/') $directory)) {
            $Errors.Add("ZIP contains unexpected entry: $name")
        }
        $bytes += $entry.Length
        if ($entry.Length -gt 4MB -or ($directory -and $entry.Length -ne 0) -or
            (($entry.ExternalAttributes -shr 16) -band 0xf000) -eq 0xa000 -or
            ($entry.ExternalAttributes -band [int][IO.FileAttributes]::ReparsePoint)) {
            $Errors.Add("ZIP entry is oversized, linked or an invalid directory: $name")
        }
    }
    if ($bytes -gt 32MB -or $Archive.Entries.Count -gt 1024) { $Errors.Add('ZIP exceeds distribution size limits.') }
    if (-not $entries.Contains('shaders/shaders.properties')) { $Errors.Add('ZIP does not contain shaders/ at its root.') }
}

function Expand-ZephDistribution($Archive, [string]$Directory) {
    # Called only after layout validation. Bound actual inflated bytes as well
    # as central-directory sizes, then use the same rules as extracted packs.
    if (-not ('Zepholume.DistributionCrc32' -as [type])) {
        Add-Type -TypeDefinition @"
namespace Zepholume {
    public static class DistributionCrc32 {
        private static readonly uint[] Table = CreateTable();

        private static uint[] CreateTable() {
            var table = new uint[256];
            for (uint index = 0; index < table.Length; index++) {
                uint value = index;
                for (int bit = 0; bit < 8; bit++) {
                    value = (value >> 1) ^ ((value & 1u) == 0 ? 0u : 0xedb88320u);
                }
                table[index] = value;
            }
            return table;
        }

        public static uint Append(uint crc, byte[] buffer, int count) {
            for (int index = 0; index < count; index++) {
                crc = (crc >> 8) ^ Table[(crc ^ buffer[index]) & 0xffu];
            }
            return crc;
        }
    }
}
"@
    }
    $buffer = [byte[]]::new(65536)
    foreach ($entry in $Archive.Entries) {
        $path = Join-Path $Directory $entry.FullName
        if ($entry.FullName.EndsWith('/')) {
            [void][IO.Directory]::CreateDirectory($path)
            continue
        }
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
        $inputStream = $entry.Open()
        try {
            $outputStream = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
            try {
                $written = 0L
                $crc = [uint32]::MaxValue
                while (($count = $inputStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
                    $written += $count
                    if ($written -gt $entry.Length) { throw "ZIP entry exceeds declared length: $($entry.FullName)" }
                    $crc = [Zepholume.DistributionCrc32]::Append($crc, $buffer, $count)
                    $outputStream.Write($buffer, 0, $count)
                }
                if ($written -ne $entry.Length) { throw "ZIP entry length mismatch: $($entry.FullName)" }
                if (($crc -bxor [uint32]::MaxValue) -ne $entry.Crc32) {
                    throw "ZIP entry CRC mismatch: $($entry.FullName)"
                }
            } finally { $outputStream.Dispose() }
        } finally { $inputStream.Dispose() }
    }
}
