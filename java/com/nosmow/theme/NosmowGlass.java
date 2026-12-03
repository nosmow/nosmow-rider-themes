package com.nosmow.theme;

import com.intellij.ide.ui.LafManager;
import com.intellij.ide.ui.laf.UIThemeLookAndFeelInfo;

import javax.swing.Timer;
import java.awt.Dialog;
import java.awt.Frame;
import java.awt.Window;

/** Aplica transparencia a las ventanas del IDE solo cuando el tema activo es uno de Nosmow. */
final class NosmowGlass {
    static final int OPACITY = Math.max(10, Math.min(100, Integer.getInteger("nosmow.opacity", 90)));
    private static final String THEME_PREFIX = "com.nosmow.theme.";
    private static final Timer DEBOUNCE = new Timer(350, e -> applyAll());

    static {
        DEBOUNCE.setRepeats(false);
    }

    private NosmowGlass() {}

    /** Reaplica tras un breve retardo (el cambio de tema puede recrear ventanas). Llamar en el EDT. */
    static void refreshLater() {
        if (WindowOpacity.isSupported()) DEBOUNCE.restart();
    }

    static int currentOpacity() {
        UIThemeLookAndFeelInfo laf = LafManager.getInstance().getCurrentUIThemeLookAndFeel();
        boolean nosmow = laf != null && laf.getId() != null && laf.getId().startsWith(THEME_PREFIX);
        return nosmow ? OPACITY : 100;
    }

    static void applyAll() {
        int opacity = currentOpacity();
        for (Window w : Window.getWindows()) {
            apply(w, opacity);
        }
    }

    static void apply(Window w, int opacity) {
        if ((w instanceof Frame || w instanceof Dialog) && w.isDisplayable()) {
            WindowOpacity.set(w, opacity);
        }
    }
}
