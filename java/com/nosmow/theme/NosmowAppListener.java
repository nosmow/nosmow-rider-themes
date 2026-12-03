package com.nosmow.theme;

import com.intellij.ide.AppLifecycleListener;

import java.awt.AWTEvent;
import java.awt.Toolkit;
import java.awt.event.WindowEvent;
import java.util.List;

/** Al arrancar Rider: aplica la opacidad y la reaplica a cada ventana/diálogo nuevo. */
public final class NosmowAppListener implements AppLifecycleListener {
    private static boolean installed;

    @Override
    public void appFrameCreated(List<String> commandLineArgs) {
        if (installed || !WindowOpacity.isSupported()) return;
        installed = true;
        Toolkit.getDefaultToolkit().addAWTEventListener(event -> {
            if (event.getID() == WindowEvent.WINDOW_OPENED && event instanceof WindowEvent we) {
                NosmowGlass.apply(we.getWindow(), NosmowGlass.currentOpacity());
            }
        }, AWTEvent.WINDOW_EVENT_MASK);
        NosmowGlass.refreshLater();
    }
}
