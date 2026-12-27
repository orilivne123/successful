# mesh_calls.pl export.json out.json : MCP calls that store every group of an export of meshkit.py in ServerStorage.ZZMesh
use strict; my ($in, $out) = @ARGV; my $prefix = ""; local $/; open F, $in or die; my $j = <F>; close F; my @calls;
sub call { my $c = shift; $c =~ s/\\/\\\\/g; $c =~ s/"/\\"/g; $c =~ s/\n/\\n/g; push @calls, qq({"name":"execute_luau","arguments":{"datamodel_type":"Edit","code":"$c"}}) }
call('local o = game.ServerStorage:FindFirstChild("ZZMesh") if o then o:Destroy() end o = Instance.new("Folder") o.Name = "ZZMesh" o.Parent = game.ServerStorage return "ready"');
while ($j =~ /"(\w+)": \{"mat": "(\w+)", "v": (\d+), "t": (\d+), "mid": \[([^\]]+)\], "half": \[([^\]]+)\], "data": "([^"]+)"\}/g) {
	my ($n, $m, $v, $t, $mid, $half, $d) = ($1, $2, $3, $4, $5, $6, $7); my $i = 0;
	while (length $d) { my $c = substr($d, 0, 180000, ''); $i++;
		call(qq(local f = game.ServerStorage.ZZMesh local g = f:FindFirstChild("$prefix$n") if not g then g = Instance.new("Folder") g.Name = "$prefix$n" g:SetAttribute("Mat", "$m") g:SetAttribute("V", $v) g:SetAttribute("T", $t) g:SetAttribute("Mid", Vector3.new($mid)) g:SetAttribute("Half", Vector3.new($half)) g.Parent = f end local s = Instance.new("StringValue") s.Name = "$i" s.Value = "$c" s.Parent = g return "$n $i"));
	}
}
open G, ">$out"; print G "[" . join(",", @calls) . "]"; print scalar(@calls), " calls\n";
