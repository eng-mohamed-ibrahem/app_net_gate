# VPN Permission Flow Diagram

## User Attempts to Block an App

```
┌─────────────────────────────────────────────────────────────────────┐
│                    User Toggles App Switch                          │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│              AppListItem._handleToggle() called                     │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│              AppController.toggleApp(app) called                    │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│           AppRepository.toggleAppBlock(app) called                  │
│                                                                     │
│   1. Toggle app.isBlocked state                                    │
│   2. If blocking: Call _ensureVpnPermission()                      │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│              AppRepository._ensureVpnPermission()                   │
│                                                                     │
│   1. Check: VpnService.isVpnPrepared()                             │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                ┌────────────┴────────────┐
                │                         │
                ▼                         ▼
    ┌───────────────────┐     ┌───────────────────────┐
    │  Already Granted  │     │   Not Granted Yet     │
    │   Return true     │     │  Request Permission   │
    └─────────┬─────────┘     └──────────┬────────────┘
              │                          │
              │                          ▼
              │              ┌───────────────────────────┐
              │              │ VpnService.               │
              │              │ requestVpnPermission()    │
              │              └──────────┬────────────────┘
              │                         │
              │                         ▼
              │              ┌───────────────────────────┐
              │              │ MainActivity shows        │
              │              │ Android VPN permission    │
              │              │ dialog                    │
              │              └──────────┬────────────────┘
              │                         │
              │              ┌──────────┴──────────┐
              │              │                     │
              │              ▼                     ▼
              │    ┌─────────────────┐   ┌─────────────────┐
              │    │  User Grants    │   │  User Denies    │
              │    │  Return true    │   │  Return false   │
              │    └────────┬────────┘   └────────┬────────┘
              │             │                     │
              └─────────────┴─────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────────────┐
│              Permission Result Returned                             │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                ┌────────────┴────────────┐
                │                         │
                ▼                         ▼
    ┌───────────────────┐     ┌───────────────────────┐
    │  Permission OK    │     │  Permission Denied    │
    │                   │     │                       │
    │  1. Save to       │     │  1. Revert toggle     │
    │     storage       │     │  2. Return false      │
    │  2. Call VPN      │     │                       │
    │     service       │     │                       │
    │  3. Return true   │     │                       │
    └─────────┬─────────┘     └──────────┬────────────┘
              │                          │
              └──────────┬───────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────────┐
│              Result Returned to UI                                  │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                ┌────────────┴────────────┐
                │                         │
                ▼                         ▼
    ┌───────────────────┐     ┌───────────────────────┐
    │  Success = true   │     │  Success = false      │
    │                   │     │                       │
    │  App is blocked   │     │  Show red SnackBar    │
    │  UI updates       │     │  "VPN permission      │
    │                   │     │   denied..."          │
    └───────────────────┘     └───────────────────────┘
```

## Key Points

1. **Permission Check**: Always checks if permission is already granted before requesting
2. **User Feedback**: Clear error message when permission is denied
3. **State Management**: Automatically reverts toggle if permission denied
4. **Non-Intrusive**: Only requests permission when user tries to block an app
5. **Persistent**: Once granted, permission persists until user revokes it in settings

## Android VPN Permission Dialog

When `VpnService.prepare()` returns a non-null Intent, Android shows a system dialog:

```
┌─────────────────────────────────────────┐
│  Connection request                     │
├─────────────────────────────────────────┤
│                                         │
│  AppNetGate wants to set up a VPN      │
│  connection that allows it to monitor  │
│  network traffic.                      │
│                                         │
│  Only accept if you trust the source.  │
│                                         │
│  ┌─────────┐         ┌──────────┐     │
│  │ CANCEL  │         │    OK    │     │
│  └─────────┘         └──────────┘     │
└─────────────────────────────────────────┘
```

## Code Flow Summary

```
UI Layer (AppListItem/HomeScreen)
    ↓
Controller Layer (AppController)
    ↓
Repository Layer (AppRepository)
    ↓
Service Layer (VpnService)
    ↓
Platform Channel (MethodChannel)
    ↓
Native Layer (MainActivity)
    ↓
Android System (VpnService.prepare())
    ↓
User Decision (Grant/Deny)
    ↓
Callback Chain (back up to UI)
```
