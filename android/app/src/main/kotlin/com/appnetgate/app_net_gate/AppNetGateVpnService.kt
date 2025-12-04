package com.appnetgate.app_net_gate

import android.content.Intent
import android.net.VpnService
import android.os.ParcelFileDescriptor
import android.content.pm.PackageManager
import android.util.Log

class AppNetGateVpnService : VpnService() {

    private var vpnInterface: ParcelFileDescriptor? = null
    private val blockedPackages = mutableSetOf<String>()

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        val packageName = intent?.getStringExtra("PACKAGE_NAME")

        if (action == "BLOCK") {
            packageName?.let { blockedPackages.add(it) }
            updateVpn()
        } else if (action == "UNBLOCK") {
            packageName?.let { blockedPackages.remove(it) }
            updateVpn()
        } else if (action == "STOP") {
            stopVpn()
        } else if (action == "START") {
            updateVpn()
        } else if (action == "SYNC") {
            val packages = intent?.getStringArrayListExtra("PACKAGES")
            if (packages != null) {
                blockedPackages.clear()
                blockedPackages.addAll(packages)
                updateVpn()
            }
        }

        return START_STICKY
    }

    private fun updateVpn() {
        try {
            if (blockedPackages.isEmpty()) {
                stopVpn()
                return
            }

            val builder = Builder()
            
            // We want to BLOCK these apps.
            // The VpnService.Builder.addAllowedApplication(String) adds an application to the VPN.
            // If we add an app to the VPN, its traffic goes through our interface.
            // If we DO NOT read/write from that interface, the traffic is dropped (Blackhole).
            
            // So, to BLOCK an app, we ADD it to the VPN.
            // To ALLOW an app, we do NOT add it (it bypasses the VPN and uses system network).
            
            for (pkg in blockedPackages) {
                try {
                    builder.addAllowedApplication(pkg)
                } catch (e: PackageManager.NameNotFoundException) {
                    Log.e("AppNetGateVpn", "Package not found: $pkg")
                }
            }

            // Configure the VPN interface
            // We need to set an address and route for the interface to be valid.
            // We use a non-routable private address.
            builder.setSession("AppNetGate")
            builder.addAddress("10.0.0.2", 32)
            builder.addRoute("0.0.0.0", 0)
            
            // Close existing interface before creating a new one
            vpnInterface?.close()
            
            // Establish the new interface
            vpnInterface = builder.establish()
            
            Log.i("AppNetGateVpn", "VPN Updated. Blocked apps: ${blockedPackages.size}")

        } catch (e: Exception) {
            Log.e("AppNetGateVpn", "Error updating VPN", e)
        }
    }

    private fun stopVpn() {
        try {
            vpnInterface?.close()
            vpnInterface = null
            stopSelf()
            Log.i("AppNetGateVpn", "VPN Stopped")
        } catch (e: Exception) {
            Log.e("AppNetGateVpn", "Error stopping VPN", e)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        stopVpn()
    }
}
