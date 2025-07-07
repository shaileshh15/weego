# WebSocket Connection Debugging Guide

## ✅ **WebSocket Implementation Fixed**

I've identified and fixed the key issue: **WebSocket connection was not being established when navigation started**.

### **Key Changes Made:**

#### 1. **Added WebSocket Connection in Navigation BLoC**
- Added `ConnectWebSocketUseCase` to `DriverNavigationBloc`
- WebSocket now connects automatically when `startTrip()` is called
- Added proper error handling with fallback to continue navigation even if WebSocket fails

#### 2. **Enhanced WebSocket Data Source**
- **Connection timeout**: Added 10-second timeout for connection establishment
- **Auto-reconnection**: Implements exponential backoff reconnection strategy (max 5 attempts)
- **Better error handling**: Detailed logging and graceful error recovery
- **Connection validation**: Waits for `channel.ready` before proceeding
- **Resource cleanup**: Properly cancels timers and closes connections

#### 3. **Improved Channel Subscription**
- **Validation**: Checks if WebSocket is connected before subscribing
- **Confirmation wait**: Adds 500ms delay after subscription for server confirmation
- **Error handling**: Throws exceptions with clear error messages

## **How to Test WebSocket Connection:**

### **Step 1: Check Logs**
When you start navigation, look for these log messages:
```
✅ WebSocket connected successfully for trip [ID]
Broadcasting location: [lat], [lng]
Location broadcast successful
```

### **Step 2: Verify Connection Flow**
1. Open the app and navigate to a trip
2. Tap "Start Navigation"
3. Check debug logs for WebSocket connection status
4. Verify location broadcasting starts automatically

### **Step 3: Connection Debugging**
If WebSocket still doesn't connect, check:

#### **A. Authentication Token**
```dart
// Check if token is valid (look for this in logs)
final token = _appPreferences.token.replaceAll('Bearer ', '');
```

#### **B. Server URL**
```dart
// Verify this URL is correct
Uri url = Uri.parse(UrlConstants.appApiWebSocketBaseUrl).replace(
  queryParameters: {"token": token},
);
```

#### **C. Network Connectivity**
- Ensure device can reach `wss://api.weego.in/cable`
- Check if SSL/TLS certificates are valid
- Verify server is running and accepting WebSocket connections

### **Step 4: Server-side Verification**
Check Rails server logs for:
1. WebSocket connection attempts
2. ActionCable channel subscriptions
3. Authentication token validation
4. TripLocationUpdateChannel activity

### **Common WebSocket Issues & Solutions:**

#### **Issue 1: Connection Timeout**
**Symptoms**: "WebSocket connection timeout" error
**Solution**: Check network connectivity and server availability

#### **Issue 2: Authentication Failed** 
**Symptoms**: Connection closes immediately
**Solution**: Verify token format and validity

#### **Issue 3: Channel Subscription Failed**
**Symptoms**: Connected but no location updates received
**Solution**: Check Rails ActionCable channel implementation

#### **Issue 4: Frequent Disconnections**
**Symptoms**: Connection drops and reconnects
**Solution**: Auto-reconnection now handles this with exponential backoff

## **WebSocket Flow Overview:**

1. **User taps "Start Navigation"**
2. **Navigation BLoC calls `_startTrip()`**
3. **`ConnectWebSocketUseCase` is executed**
4. **`VehicleTrackingRepository.startTracking()` is called**
5. **`WebSocketDataSource.connectWebSocket()` establishes connection**
6. **`WebSocketDataSource.subscribeChannel()` subscribes to trip channel**
7. **Location broadcasting starts every 5 seconds**
8. **Real-time location updates sent via WebSocket**

## **Next Steps:**

1. **Test the navigation** with the updated code
2. **Check logs** for WebSocket connection status
3. **Verify server logs** for incoming WebSocket connections
4. **Monitor location broadcasting** in real-time

The WebSocket connection should now work automatically when navigation starts! 🎉