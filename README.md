# AppNetGate

AppNetGate is an Android-first Flutter application that allows users to control internet access for specific installed applications using a local VPN interface (Sinkhole).

## Features

-   **Scan Apps**: Lists all installed applications with icons.
-   **Per-App Control**: Toggle internet access for individual apps.
-   **Dashboard**: View total, blocked, and allowed app counts.
-   **Global Switch**: Block or Unblock all apps at once.
-   **Persistence**: Remembers your choices across restarts.
-   **No Root Required**: Uses Android's `VpnService`.

## Getting Started

### Prerequisites

-   Flutter SDK (Latest Stable)
-   Android Studio / Android SDK
-   Android Device or Emulator (API 21+)

### Build & Run

1.  **Clone the repository**:
    ```bash
    git clone <repo_url>
    cd app_net_gate
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Run on Android**:
    ```bash
    flutter run
    ```

## Android Manifest Changes

To enable the VPN functionality, the following changes were made to `android/app/src/main/AndroidManifest.xml`:

1.  **Permissions**:
    ```xml
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE"/>
    ```

2.  **Service Registration**:
    ```xml
    <service
        android:name=".AppNetGateVpnService"
        android:exported="false"
        android:permission="android.permission.BIND_VPN_SERVICE">
        <intent-filter>
            <action android:name="android.net.VpnService"/>
        </intent-filter>
    </service>
    ```

## Technical Details

### How it Works (Android)

AppNetGate uses the Android `VpnService` to create a local VPN interface.
-   **Blocking**: When an app is "blocked", it is added to the VPN's allowed list (`builder.addAllowedApplication(packageName)`). This routes its traffic into the VPN interface.
-   **Sinkhole**: The VPN interface is established but does not forward traffic to the internet. It effectively drops the packets, blocking internet access for those apps.
-   **Allowing**: When an app is "allowed", it is removed from the VPN configuration. Its traffic bypasses the VPN and goes directly to the system network.

### iOS Limitations

**AppNetGate is NOT available on iOS.**

iOS runs apps in a strict sandbox. Apple does not provide a public API that allows one application to control the network access of other applications directly (like a firewall).
-   **Network Extension Framework**: While iOS has VPN APIs (`NEPacketTunnelProvider`), they are designed for enterprise VPNs or content filtering (supervised devices), not for general per-app firewalling by a user-installed app without MDM (Mobile Device Management).
-   **Inter-App Communication**: iOS apps cannot query the list of installed apps (privacy restriction) nor modify their entitlements.

Therefore, this functionality is technically not feasible on standard consumer iOS devices without jailbreaking.

## Testing

Run unit tests:
```bash
flutter test
```
