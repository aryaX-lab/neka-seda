package com.example.neka_seda
import android.service.quicksettings.TileService
class NekaTile : TileService() {
    override fun onClick() { super.onClick(); val i = packageManager.getLaunchIntentForPackage(packageName); if (i != null) { i.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK); startActivity(i) } }
}