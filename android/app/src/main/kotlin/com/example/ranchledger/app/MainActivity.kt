package com.ranchledger.app

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.android.TransparencyMode

class MainActivity : FlutterActivity() {

    private fun isMotoGPlay(): Boolean {
        val model = Build.MODEL?.lowercase() ?: ""
        return model.contains("moto g play")
    }

    override fun getRenderMode(): RenderMode {
        // Force CPU SurfaceView on Moto G Play
        return if (isMotoGPlay()) RenderMode.surface else RenderMode.texture
    }

    override fun getTransparencyMode(): TransparencyMode {
        return TransparencyMode.opaque
    }
}
