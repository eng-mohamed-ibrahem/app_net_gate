package com.appnetgate.app_net_gate

import android.content.Intent
import android.net.VpnService
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.appnetgate/vpn"
    private val VPN_REQUEST_CODE = 0x0F
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestVpnPermission" -> {
                    val intent = VpnService.prepare(this)
                    if (intent != null) {
                        pendingResult = result
                        startActivityForResult(intent, VPN_REQUEST_CODE)
                    } else {
                        // VPN permission already granted
                        result.success(true)
                    }
                }
                "isVpnPrepared" -> {
                    val intent = VpnService.prepare(this)
                    result.success(intent == null)
                }
                "startVpn" -> {
                    val intent = VpnService.prepare(this)
                    if (intent != null) {
                        pendingResult = result
                        startActivityForResult(intent, VPN_REQUEST_CODE)
                    } else {
                        // Permission already granted, start VPN service
                        val serviceIntent = Intent(this, AppNetGateVpnService::class.java)
                        serviceIntent.action = "START"
                        startService(serviceIntent)
                        result.success(null)
                    }
                }
                "stopVpn" -> {
                    val intent = Intent(this, AppNetGateVpnService::class.java)
                    intent.action = "STOP"
                    startService(intent)
                    result.success(null)
                }
                "blockApp" -> {
                    val packageName = call.argument<String>("packageName")
                    val prepareIntent = VpnService.prepare(this)
                    if (prepareIntent != null) {
                        // VPN permission not granted
                        result.error("VPN_NOT_PREPARED", "VPN permission not granted", null)
                    } else {
                        val intent = Intent(this, AppNetGateVpnService::class.java)
                        intent.action = "BLOCK"
                        intent.putExtra("PACKAGE_NAME", packageName)
                        startService(intent)
                        result.success(null)
                    }
                }
                "unblockApp" -> {
                    val packageName = call.argument<String>("packageName")
                    val intent = Intent(this, AppNetGateVpnService::class.java)
                    intent.action = "UNBLOCK"
                    intent.putExtra("PACKAGE_NAME", packageName)
                    startService(intent)
                    result.success(null)
                }
                "syncBlockedApps" -> {
                    val packages = call.argument<List<String>>("packages")
                    val prepareIntent = VpnService.prepare(this)
                    if (prepareIntent != null && !packages.isNullOrEmpty()) {
                        // VPN permission not granted and we have apps to block
                        result.error("VPN_NOT_PREPARED", "VPN permission not granted", null)
                    } else {
                        val intent = Intent(this, AppNetGateVpnService::class.java)
                        intent.action = "SYNC"
                        intent.putStringArrayListExtra("PACKAGES", ArrayList(packages))
                        startService(intent)
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == VPN_REQUEST_CODE) {
            if (resultCode == RESULT_OK) {
                // Permission granted, start VPN service
                val intent = Intent(this, AppNetGateVpnService::class.java)
                intent.action = "START"
                startService(intent)
                pendingResult?.success(true)
            } else {
                // Permission denied
                pendingResult?.success(false)
            }
            pendingResult = null
        }
    }
}

