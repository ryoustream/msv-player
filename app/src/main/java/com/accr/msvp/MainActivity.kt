package com.accr.msvp

import android.os.Bundle
import android.view.Choreographer
import android.view.SurfaceHolder
import androidx.appcompat.app.AppCompatActivity
import com.accr.msvp.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity(), SurfaceHolder.Callback, Choreographer.FrameCallback {

    private lateinit var binding: ActivityMainBinding
    private var renderLoopActive = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        // Proyek ini hanya build untuk arm64-v8a, jadi RIFE selalu unlocked —
        // isRifeEnabled() tetap dipanggil sebagai sanity check native bridge hidup.
        check(NativeBridge.isRifeEnabled()) { "RIFE seharusnya selalu unlocked di arm64-v8a" }
        binding.textEngineStatus.text = "RIFE: unlocked"

        binding.surfaceRender.holder.addCallback(this)
    }

    override fun surfaceCreated(holder: SurfaceHolder) {
        NativeBridge.nativeSurfaceCreated(holder.surface)
        renderLoopActive = true
        Choreographer.getInstance().postFrameCallback(this)
    }

    override fun surfaceChanged(holder: SurfaceHolder, format: Int, width: Int, height: Int) {
        NativeBridge.nativeSurfaceChanged(width, height)
    }

    override fun surfaceDestroyed(holder: SurfaceHolder) {
        renderLoopActive = false
        NativeBridge.nativeSurfaceDestroyed()
    }

    override fun doFrame(frameTimeNanos: Long) {
        if (!renderLoopActive) return
        NativeBridge.nativeRenderFrame()
        Choreographer.getInstance().postFrameCallback(this)
    }

    override fun onDestroy() {
        renderLoopActive = false
        super.onDestroy()
    }
}
