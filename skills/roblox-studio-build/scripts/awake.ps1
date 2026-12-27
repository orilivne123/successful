# keeps the screen on while filming; ends by itself
param([int]$Minutes=90)
Add-Type @'
using System; using System.Runtime.InteropServices;
public class AW { [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);
[DllImport("user32.dll")] public static extern void mouse_event(uint f,int x,int y,uint d,IntPtr e); }
'@
[AW]::mouse_event(1,2,0,0,[IntPtr]::Zero); Start-Sleep -Milliseconds 80; [AW]::mouse_event(1,-2,0,0,[IntPtr]::Zero)
"state " + [AW]::SetThreadExecutionState([uint32]"0x80000003")
$end=(Get-Date).AddMinutes($Minutes); while((Get-Date) -lt $end){ Start-Sleep -Seconds 20; [void][AW]::SetThreadExecutionState([uint32]"0x80000003") }
