package com.nosmow.theme;

import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.SymbolLookup;
import java.lang.invoke.MethodHandle;

import static java.lang.foreign.ValueLayout.JAVA_BYTE;
import static java.lang.foreign.ValueLayout.JAVA_INT;
import static java.lang.foreign.ValueLayout.JAVA_LONG;

/** Llamadas a user32.dll (Foreign Function API) para la opacidad de una ventana nativa. */
final class Win32Alpha {
    private static final int GWL_EXSTYLE = -20;
    private static final long WS_EX_LAYERED = 0x80000L;
    private static final int LWA_ALPHA = 0x2;

    private static final MethodHandle GET_LONG;
    private static final MethodHandle SET_LONG;
    private static final MethodHandle SET_LAYERED;

    static {
        Linker linker = Linker.nativeLinker();
        SymbolLookup user32 = SymbolLookup.libraryLookup("user32", java.lang.foreign.Arena.global());
        GET_LONG = linker.downcallHandle(user32.find("GetWindowLongPtrW").orElseThrow(),
                FunctionDescriptor.of(JAVA_LONG, JAVA_LONG, JAVA_INT));
        SET_LONG = linker.downcallHandle(user32.find("SetWindowLongPtrW").orElseThrow(),
                FunctionDescriptor.of(JAVA_LONG, JAVA_LONG, JAVA_INT, JAVA_LONG));
        SET_LAYERED = linker.downcallHandle(user32.find("SetLayeredWindowAttributes").orElseThrow(),
                FunctionDescriptor.of(JAVA_INT, JAVA_LONG, JAVA_INT, JAVA_BYTE, JAVA_INT));
    }

    private Win32Alpha() {}

    /** percent: 10..100. Con 100 se quita el estilo layered (ventana totalmente opaca). */
    static void setOpacity(long hwnd, int percent) throws Throwable {
        long ex = (long) GET_LONG.invokeExact(hwnd, GWL_EXSTYLE);
        if (percent >= 100) {
            if ((ex & WS_EX_LAYERED) != 0) {
                long ignored = (long) SET_LONG.invokeExact(hwnd, GWL_EXSTYLE, ex & ~WS_EX_LAYERED);
            }
            return;
        }
        if ((ex & WS_EX_LAYERED) == 0) {
            long ignored = (long) SET_LONG.invokeExact(hwnd, GWL_EXSTYLE, ex | WS_EX_LAYERED);
        }
        byte alpha = (byte) Math.round(Math.max(10, percent) * 255 / 100.0);
        int ignored = (int) SET_LAYERED.invokeExact(hwnd, 0, alpha, LWA_ALPHA);
    }
}
