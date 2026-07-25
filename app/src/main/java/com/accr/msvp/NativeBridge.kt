package com.accr.msvp

import android.view.Surface

object NativeBridge {
    init {
        System.loadLibrary("msvp_engine")
    }

    external fun isRifeEnabled(): Boolean

    external fun nativeSurfaceCreated(surface: Surface)
    external fun nativeSurfaceChanged(width: Int, height: Int)
    external fun nativeSurfaceDestroyed()
    external fun nativeRenderFrame()
}
