package com.melika.nekaseda

import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

class NekaTile : TileService() {
    override fun onStartListening() {
        val p = getSharedPreferences("neka_bridge", MODE_PRIVATE)
        qsTile?.apply {
            label = p.getString("title", "نکا صدا")
            state = if (p.getBoolean("playing", false)) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
            updateTile()
        }
    }
    override fun onClick() {
        MediaControl.send(this, NekaWidget.ACTION_PLAY)
        onStartListening()
    }
    companion object {
        fun request(context: Context) {
            if (Build.VERSION.SDK_INT >= 24) {
                requestListeningState(context, ComponentName(context, NekaTile::class.java))
            }
        }
    }
}