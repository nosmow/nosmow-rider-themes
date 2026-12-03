package com.nosmow.theme;

import com.intellij.openapi.diagnostic.Logger;
import com.intellij.openapi.util.SystemInfo;

import javax.swing.JRootPane;
import javax.swing.RootPaneContainer;
import java.awt.Component;
import java.awt.Window;
import java.lang.reflect.Method;

/**
 * Cambia la opacidad de una ventana decorada según el sistema operativo:
 *  - Windows: estilo WS_EX_LAYERED vía user32 (Win32Alpha).
 *  - macOS:   client property "Window.alpha" del JRootPane (soportada por el AWT de macOS).
 *  - Linux X11: peer.setOpacity(), que fija _NET_WM_WINDOW_OPACITY (requiere un compositor).
 *  - Wayland u otros: no soportado, no hace nada.
 */
final class WindowOpacity {
    private static final Logger LOG = Logger.getInstance(WindowOpacity.class);
    private static boolean warned;

    private WindowOpacity() {}

    static boolean isSupported() {
        return SystemInfo.isWindows || SystemInfo.isMac || (SystemInfo.isLinux && isX11Toolkit());
    }

    /** En Linux, el AWT de X11 es sun.awt.X11.XToolkit; el de Wayland (WLToolkit) no soporta opacidad. */
    private static boolean isX11Toolkit() {
        return java.awt.Toolkit.getDefaultToolkit().getClass().getName().endsWith("XToolkit");
    }

    /** percent: 10..100 (100 = opaca). */
    static void set(Window w, int percent) {
        if (!isSupported()) return;
        try {
            if (SystemInfo.isWindows) {
                long hwnd = (long) invokePeer(w, "getHWnd");
                if (hwnd != 0) Win32Alpha.setOpacity(hwnd, percent);
            } else if (SystemInfo.isMac) {
                JRootPane root = w instanceof RootPaneContainer rpc ? rpc.getRootPane() : null;
                if (root != null) root.putClientProperty("Window.alpha", percent / 100f);
            } else {
                invokePeer(w, "setOpacity", percent / 100f);
            }
        } catch (Throwable t) {
            if (!warned) {
                warned = true;
                LOG.warn("Nosmow Themes: window transparency is not available on this system", t);
            }
        }
    }

    /** Llama a un método público del peer nativo de AWT (getHWnd, setOpacity…). */
    private static Object invokePeer(Component c, String name, Object... args) throws Exception {
        Object accessor = Class.forName("sun.awt.AWTAccessor").getMethod("getComponentAccessor").invoke(null);
        Method getPeer = Class.forName("sun.awt.AWTAccessor$ComponentAccessor").getMethod("getPeer", Component.class);
        Object peer = getPeer.invoke(accessor, c);
        if (peer == null) return 0L;
        Method m = args.length == 0
                ? peer.getClass().getMethod(name)
                : peer.getClass().getMethod(name, float.class);
        m.setAccessible(true);
        return m.invoke(peer, args);
    }
}
