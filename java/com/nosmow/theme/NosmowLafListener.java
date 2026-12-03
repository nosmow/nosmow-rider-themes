package com.nosmow.theme;

import com.intellij.ide.ui.LafManager;
import com.intellij.ide.ui.LafManagerListener;

/** Al cambiar de tema: transparente si es Nosmow, opaco si no. */
public final class NosmowLafListener implements LafManagerListener {
    @Override
    public void lookAndFeelChanged(LafManager source) {
        NosmowGlass.refreshLater();
    }
}
