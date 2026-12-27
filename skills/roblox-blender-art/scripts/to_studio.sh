# Bring an export of meshkit.py into the open Studio. Needs studio.sh of the skill roblox-studio-build (rbx, rbxlua, $RBX) and perl.
ART="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# mesh_send <export.json> : the numbers of every group go to ServerStorage.ZZMesh
mesh_send(){ perl "$ART/mesh_calls.pl" "$1" "$RBX/zzmesh_in.json" && rbx zzmesh 1500 < "$RBX/zzmesh_in.json" | grep -c "execute_luau" ; }   # prints the number of answers: must equal the calls
# mesh_try "<names or empty>" : shows them in workspace.ZZPreview at 0, 50, 0. Nothing is uploaded, so look at it first
mesh_try(){ sed "s/NAMELIST/$1/; s/MODE/try/" "$ART/mesh_build.luau" > "$RBX/zzb.luau"; rbxlua zzbuild Edit "$RBX/zzb.luau"; }
# mesh_upload "<names or empty>" "<game name>" : uploads to the account that is signed in and keeps templates in ReplicatedStorage.Meshes
mesh_upload(){ sed "s/NAMELIST/$1/; s/MODE/upload/; s/GAMENAME/$2/" "$ART/mesh_build.luau" > "$RBX/zzb.luau"; rbxlua zzbuild Edit "$RBX/zzb.luau"; }
# mesh_clean : removes the numbers and the preview
mesh_clean(){ echo 'for _, x in { game.ServerStorage:FindFirstChild("ZZMesh") or false, workspace:FindFirstChild("ZZPreview") or false } do if x then x:Destroy() end end return "clean"' > "$RBX/zzc.luau"; rbxlua zzclean Edit "$RBX/zzc.luau"; }
