package com.sondaudioplay.player

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val codigoPermissaoAudio = 4321
    private var resultadoPendente: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Canal usado pelo Dart para pedir a permissão de áudio.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "sondaudioplay/permissao"
        ).setMethodCallHandler { call, result ->
            if (call.method == "solicitarAudio") {
                solicitarPermissaoAudio(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun permissaoNecessaria(): String {
        return if (Build.VERSION.SDK_INT >= 33) {
            // Android 13+
            Manifest.permission.READ_MEDIA_AUDIO
        } else {
            // Android 6 a 12
            Manifest.permission.READ_EXTERNAL_STORAGE
        }
    }

    private fun solicitarPermissaoAudio(result: MethodChannel.Result) {
        val permissao = permissaoNecessaria()

        val jaConcedida = if (Build.VERSION.SDK_INT >= 23) {
            checkSelfPermission(permissao) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            true
        }

        if (jaConcedida) {
            result.success(true)
            return
        }

        if (resultadoPendente != null) {
            result.error(
                "EM_ANDAMENTO",
                "Já há uma solicitação em andamento.",
                null
            )
            return
        }

        resultadoPendente = result

        if (Build.VERSION.SDK_INT >= 23) {
            requestPermissions(arrayOf(permissao), codigoPermissaoAudio)
        } else {
            resultadoPendente?.success(false)
            resultadoPendente = null
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        if (requestCode == codigoPermissaoAudio) {
            val concedida = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED

            resultadoPendente?.success(concedida)
            resultadoPendente = null
        }
    }
}
