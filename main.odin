package win32_software_rendering

import win "core:sys/windows"
import "core:fmt"
import "core:unicode/utf16"

g_szClassName := win.L("myWindowClass")

WndProc :: proc "stdcall" (hwnd : win.HWND, msg : win.UINT, wParam : win.WPARAM, lParam : win.LPARAM) -> win.LRESULT
{
    switch(msg)
    {
        case win.WM_CLOSE : {
            win.DestroyWindow(hwnd)
            return 0
        }
        case win.WM_DESTROY : {
            win.PostQuitMessage(0)
            return 0
        }
        case : return win.DefWindowProcW(hwnd, msg, wParam, lParam)
    }
}

main :: proc(){
    hInstance := win.HINSTANCE(win.GetModuleHandleW(nil))
	assert(hInstance != nil, "Failed to fetch current instance")

    wc : win.WNDCLASSEXW
    hwnd : win.HWND
    Msg : win.MSG

    wc.cbSize = size_of(win.WNDCLASSEXW)
    wc.style = 0
    wc.lpfnWndProc = WndProc
    wc.cbClsExtra = 0
    wc.cbWndExtra = 0
    wc.hInstance = hInstance

    // test := win.L(win.IDI_APPLICATION)

    // test := utf16.encode_string_to_cstring16(string(win.IDI_APPLICATION))
    wc.hIcon = win.LoadIconW(nil, cast(win.wstring)cast(rawptr)win.IDI_APPLICATION)
    wc.hCursor = win.LoadCursorW(nil, cast(win.wstring)cast(rawptr)win.IDC_CROSS)
    wc.hbrBackground = cast(win.HBRUSH)cast(uintptr)(win.COLOR_WINDOW + 1)
    wc.lpszMenuName  = nil;
    wc.lpszClassName  = cast(cstring16)g_szClassName
    wc.hIconSm = win.LoadIconW(nil, cast(win.wstring)cast(rawptr)win.IDI_APPLICATION)

    if(!cast(bool)win.RegisterClassExW(&wc))
    {
        win.MessageBoxW(nil, "Window registration failed!", "Error!", win.MB_ICONEXCLAMATION | win.MB_OK)
        return
    }

    hwnd = win.CreateWindowExW(
        win.WS_EX_CLIENTEDGE,
        cast(cstring16)g_szClassName,
        "Title of the window",
        win.WS_OVERLAPPEDWINDOW, 
        win.CW_USEDEFAULT, win.CW_USEDEFAULT, 240, 120, 
        nil, nil, hInstance, nil
    )

    fmt.print(hwnd)

    if(hwnd == nil)
    {
        win.MessageBoxW(nil, "Window creation failed!", "Error!", win.MB_ICONEXCLAMATION | win.MB_OK);
        return
    }

    win.ShowWindow(hwnd, 1)
    win.UpdateWindow(hwnd)

    for(win.GetMessageW(&Msg, nil, 0,0) > 0)
    {
        win.TranslateMessage(&Msg)
        win.DispatchMessageW(&Msg)
    }
    return
}

