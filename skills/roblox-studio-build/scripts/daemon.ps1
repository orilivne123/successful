param([string]$Q, [string]$Place = "")
$exe = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions\version-*\StudioMCP.exe" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
if(-not $exe){ "StudioMCP.exe not found: update Roblox Studio"; exit 1 }
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName=$exe; $psi.Arguments='--stdio'; $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true
$psi.RedirectStandardInput=$true; $psi.RedirectStandardOutput=$true
$psi.StandardOutputEncoding=[Text.Encoding]::UTF8
$p=[System.Diagnostics.Process]::Start($psi)
Add-Type -AssemblyName System.Web.Extensions
$js=New-Object System.Web.Script.Serialization.JavaScriptSerializer; $js.MaxJsonLength=200000000; $js.RecursionLimit=200
function Send-Msg($s){ $b=[Text.Encoding]::UTF8.GetBytes($s+"`n"); $p.StandardInput.BaseStream.Write($b,0,$b.Length); $p.StandardInput.BaseStream.Flush() }
$script:pending=$null
function Read-Id($id,$ms){
  $end=(Get-Date).AddMilliseconds($ms)
  while((Get-Date) -lt $end){
    if(-not $script:pending){ $script:pending=$p.StandardOutput.ReadLineAsync() }
    $left=[int]($end-(Get-Date)).TotalMilliseconds; if($left -lt 1){break}
    if($script:pending.Wait($left)){ $l=$script:pending.Result; $script:pending=$null
      if($null -eq $l){ return $null }
      if($l -match ('"id":'+$id+'[,}]')){ return $l } } }
  return $null }
try {
  Send-Msg '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"local-dev","version":"1.0"}}}'
  $null=Read-Id 1 8000
  Send-Msg '{"jsonrpc":"2.0","method":"notifications/initialized"}'
  $id=10; $studio=$null
  [IO.File]::WriteAllText("$Q\ready","1")
  while(-not $p.HasExited -and -not (Test-Path "$Q\stop")){
    $f=Get-ChildItem "$Q\*.json" -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -First 1
    if(-not $f){ Start-Sleep -Milliseconds 100; continue }
    $base=$f.BaseName; $out=New-Object Text.StringBuilder
    try {
      $reqs=$js.DeserializeObject([IO.File]::ReadAllText($f.FullName)); $n=0
      foreach($r in $reqs){ $n++
        if($r.name -ne 'list_roblox_studios'){
          if(-not $studio){
            for($t=0;$t -lt 40 -and -not $studio;$t++){ $id++; Send-Msg ('{"jsonrpc":"2.0","id":'+$id+',"method":"tools/call","params":{"name":"list_roblox_studios","arguments":{}}}')
              $x=Read-Id $id 5000; if($x){ $all=@($js.DeserializeObject($js.DeserializeObject($x).result.content[0].text).studios | Where-Object { $_.mode -ne 'Unavailable' }); if($Place){ $all=@($all | Where-Object { "$($_.placeId)" -eq $Place }) }
              if($all.Count -eq 1){ $studio=$all[0].id } elseif($all.Count -gt 1){ throw "several places are open in Studio, start the daemon with -Place <place id>" } }
            if(-not $studio){ Start-Sleep -Milliseconds 400 } }
            if(-not $studio){ throw "the place $Place is not open in Studio" } }
          $r.arguments['studio_id']=$studio }
        $to=120; if($r.ContainsKey('_timeout')){ $to=[int]$r['_timeout']; $null=$r.Remove('_timeout') }
        $id++
        Send-Msg ($js.Serialize(@{jsonrpc='2.0';id=$id;method='tools/call';params=$r}))
        $res=Read-Id $id ($to*1000)
        if(-not $res){ $null=$out.AppendLine("[$n] $($r.name): TIMEOUT"); continue }
        $o=$js.DeserializeObject($res)
        if($o.error){ $null=$out.AppendLine("[$n] $($r.name): ERROR $($js.Serialize($o.error))"); continue }
        if($o.result.isError -and ($res -match "not connected|Target is closed|No Roblox Studio")){ $studio=$null }
        $c=0
        foreach($x in $o.result.content){ $c++
          if($x.type -eq 'text'){ $null=$out.AppendLine("[$n] $($r.name)$(if($o.result.isError){' (isError)'}): $($x.text)") }
          elseif($x.type -eq 'image'){ $g="$Q\${base}_${n}_$c.$(if($x.mimeType -match 'png'){'png'}else{'jpg'})"; [IO.File]::WriteAllBytes($g,[Convert]::FromBase64String($x.data)); $null=$out.AppendLine("[$n] image -> $g") } } }
    } catch { $null=$out.AppendLine("DAEMON ERROR: $_") }
    Remove-Item $f.FullName -Confirm:$false
    [IO.File]::WriteAllText("$Q\$base.tmp",$out.ToString()); Move-Item "$Q\$base.tmp" "$Q\$base.out" -Force
  }
} finally { if(-not $p.HasExited){ $p.Kill() } }
