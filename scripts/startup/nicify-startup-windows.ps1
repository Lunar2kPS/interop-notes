# Nicify Startup Windows
# This maximizes our VS Code windows, and then minimizes them down into the taskbar, so we don't have to keep doing that every morning when we restart the computer.

if (-not ([System.Management.Automation.PSTypeName]'VsCodeWin').Type) {
    Add-Type @"
        using System;
        using System.Collections.Generic;
        using System.Diagnostics;
        using System.Runtime.InteropServices;
        using System.Text;

        public static class VsCodeWin {
            public delegate bool EnumProc(IntPtr hWnd, IntPtr lParam);

            [DllImport("user32.dll")]   public static extern bool EnumWindows(EnumProc cb, IntPtr l);
            [DllImport("user32.dll")]   public static extern bool IsWindowVisible(IntPtr hWnd);
            [DllImport("user32.dll", CharSet = CharSet.Unicode)]    public static extern int GetWindowText(IntPtr hWnd, StringBuilder s, int n);
            [DllImport("user32.dll")]   public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
            [DllImport("user32.dll")]   public static extern bool GetWindowPlacement(IntPtr hWnd, ref WINDOWPLACEMENT lpwndpl);
            [DllImport("user32.dll")]   public static extern bool SetWindowPlacement(IntPtr hWnd, ref WINDOWPLACEMENT lpwndpl);

            [StructLayout(LayoutKind.Sequential)]   public struct POINT { public int X; public int Y; }
            [StructLayout(LayoutKind.Sequential)]   public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
            [StructLayout(LayoutKind.Sequential)]
            public struct WINDOWPLACEMENT {
                public int length;
                public int flags;
                public int showCmd;
                public POINT ptMinPosition;
                public POINT ptMaxPosition;
                public RECT rcNormalPosition;
            }

            const int SW_SHOWMINIMIZED = 2;
            const int SW_MAXIMIZE = 3;
            const int WPF_RESTORETOMAXIMIZED = 2;

            [DllImport("user32.dll")]
            [return: MarshalAs(UnmanagedType.Bool)]
            public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

            public static List<long> FindCodeWindowHandles() {
                List<long> list = new List<long>();
                EnumWindows((h, l) => {
                    if (!IsWindowVisible(h))
                        return true;
                    uint pid;
                    GetWindowThreadProcessId(h, out pid);
                    try {
                        Process p = Process.GetProcessById((int) pid);
                        if (!p.ProcessName.Equals("Code", StringComparison.OrdinalIgnoreCase))
                            return true;
                    } catch {
                        return true;
                    }
                    StringBuilder sb = new StringBuilder(512);
                    if (GetWindowText(h, sb, sb.Capacity) <= 0)
                        return true;
                    if (sb.ToString().IndexOf("Visual Studio Code", StringComparison.OrdinalIgnoreCase) < 0)
                        return true;
                    list.Add(h.ToInt64());
                    return true;
                }, IntPtr.Zero);
                return list;
            }

            public static void MinimizeRestoringMaximized(long handle) {
                IntPtr h = new IntPtr(handle);
                WINDOWPLACEMENT wp = new WINDOWPLACEMENT();
                wp.length = Marshal.SizeOf(typeof(WINDOWPLACEMENT));
                GetWindowPlacement(h, ref wp);
                wp.showCmd = SW_SHOWMINIMIZED;
                wp.flags = WPF_RESTORETOMAXIMIZED;
                SetWindowPlacement(h, ref wp);
            }

            public static void MaximizeWindow(long handle) {
                ShowWindow(new IntPtr(handle), SW_MAXIMIZE);
            }
        }
"@
}

foreach ($handle in [VsCodeWin]::FindCodeWindowHandles()) {
    [VSCodeWin]::MaximizeWindow($handle)
}
