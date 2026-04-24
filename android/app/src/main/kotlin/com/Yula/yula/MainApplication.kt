package com.Yula.yula
import android.app.Application

import com.yandex.mapkit.MapKitFactory

class MainApplication: Application() {
  override fun onCreate() {
    super.onCreate()
    MapKitFactory.setLocale("ru_Ru") // Your preferred language. Not required, defaults to system language
    MapKitFactory.setApiKey("29912d8e-0cd4-4f9f-83b5-09c4de40c494") // Your generated API key
  }
}