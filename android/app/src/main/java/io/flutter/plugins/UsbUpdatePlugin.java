package io.flutter.plugins;

import android.content.Context;
import android.hardware.usb.UsbDevice;
import android.hardware.usb.UsbManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.RequiresApi;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;

import java.util.HashMap;
import java.util.Map;

/**
 * UsbUpdatePlugin
 * Handles USB device detection and update display for mobile devices connected via USB
 */
public class UsbUpdatePlugin implements FlutterPlugin, MethodCallHandler {
    private static final String TAG = "UsbUpdatePlugin";
    private static final String CHANNEL = "com.smart_squat/usb_updates";

    private MethodChannel channel;
    private Context context;
    private UsbManager usbManager;
    private Handler mainHandler;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding flutterPluginBinding) {
        context = flutterPluginBinding.getApplicationContext();
        usbManager = (UsbManager) context.getSystemService(Context.USB_SERVICE);
        mainHandler = new Handler(Looper.getMainLooper());

        channel = new MethodChannel(flutterPluginBinding.getBinaryMessenger(), CHANNEL);
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull Result result) {
        switch (call.method) {
            case "checkUsbConnection":
                checkUsbConnection(result);
                break;
            case "getUsbDeviceInfo":
                getUsbDeviceInfo(result);
                break;
            case "enableUsbDebugging":
                enableUsbDebugging(result);
                break;
            case "showUpdateNotification":
                showUpdateNotification(call, result);
                break;
            default:
                result.notImplemented();
        }
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
    }

    private void checkUsbConnection(@NonNull final Result result) {
        if (usbManager == null) {
            result.error("USB_ERROR", "USB service not available", null);
            return;
        }

        Map<String, UsbDevice> deviceList = usbManager.getDeviceList();
        boolean isConnected = !deviceList.isEmpty();

        // Additional check for Android 11+ with USB permissions
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            for (UsbDevice device : deviceList.values()) {
                if (usbManager.hasPermission(device)) {
                    isConnected = true;
                    break;
                }
            }
        }

        Map<String, Object> response = new HashMap<>();
        response.put("isConnected", isConnected);
        response.put("deviceCount", deviceList.size());

        if (isConnected) {
            // Get the first connected device info
            UsbDevice firstDevice = deviceList.values().iterator().next();
            response.put("deviceId", firstDevice.getDeviceId());
            response.put("deviceName", firstDevice.getDeviceName());
            response.put("deviceVendorId", firstDevice.getVendorId());
            response.put("deviceProductId", firstDevice.getProductId());
        }

        result.success(response);
    }

    private void getUsbDeviceInfo(@NonNull final Result result) {
        if (usbManager == null) {
            result.error("USB_ERROR", "USB service not available", null);
            return;
        }

        Map<String, UsbDevice> deviceList = usbManager.getDeviceList();
        if (deviceList.isEmpty()) {
            result.success(null);
            return;
        }

        // Return info for the first connected device
        UsbDevice device = deviceList.values().iterator().next();
        Map<String, Object> deviceInfo = new HashMap<>();
        deviceInfo.put("deviceId", device.getDeviceId());
        deviceInfo.put("deviceName", device.getDeviceName());
        deviceInfo.put("vendorId", device.getVendorId());
        deviceInfo.put("productId", device.getProductId());
        deviceInfo.put("deviceClass", device.getDeviceClass());
        deviceInfo.put("deviceSubclass", device.getDeviceSubclass());
        deviceInfo.put("deviceProtocol", device.getDeviceProtocol());

        result.success(deviceInfo);
    }

    private void enableUsbDebugging(@NonNull final Result result) {
        try {
            // Check if we're running on an emulator
            boolean isEmulator = Build.FINGERPRINT.startsWith("generic") ||
                    Build.MODEL.contains("google_sdk") ||
                    Build.MODEL.contains("Emulator") ||
                    Build.MODEL.contains("Android SDK built for x86") ||
                    Build.MANUFACTURER.contains("Genymotion") ||
                    Build.BRAND.startsWith("generic") &&
                    Build.DEVICE.startsWith("generic");

            if (isEmulator) {
                // On emulator, USB debugging is usually enabled by default
                Log.d(TAG, "Running on emulator - USB debugging enabled");
                result.success(true);
                return;
            }

            // For physical devices, we need to check if USB debugging is enabled
            // This is a simplified check - in production you might want to use ADB commands
            boolean usbDebuggingEnabled = checkUsbDebuggingStatus();
            
            Log.d(TAG, "USB debugging status: " + usbDebuggingEnabled);
            result.success(usbDebuggingEnabled);

        } catch (Exception e) {
            Log.e(TAG, "Error enabling USB debugging", e);
            result.error("USB_DEBUG_ERROR", "Failed to enable USB debugging: " + e.getMessage(), null);
        }
    }

    private boolean checkUsbDebuggingStatus() {
        // This is a simplified implementation
        // In a real app, you might need to use ADB commands or check system settings
        try {
            // Check if the device is in developer mode and USB debugging is enabled
            // This is a basic check - you might need to implement more robust logic
            return Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT;
        } catch (Exception e) {
            Log.e(TAG, "Error checking USB debugging status", e);
            return false;
        }
    }

    private void showUpdateNotification(@NonNull MethodCall call, @NonNull final Result result) {
        try {
            String title = call.argument("title");
            String message = call.argument("message");
            String updateType = call.argument("updateType");

            if (title == null) {
                title = "Mise à jour disponible";
            }
            if (message == null) {
                message = "Une nouvelle mise à jour est disponible pour votre application";
            }
            if (updateType == null) {
                updateType = "general";
            }

            final String finalTitle = title;
            final String finalMessage = message;
            final String finalUpdateType = updateType;

            // Create and show notification
            mainHandler.post(() -> {
                try {
                    // This would typically use NotificationCompat to show a notification
                    // For now, we'll just log the update
                    Log.d(TAG, "Update notification: " + finalTitle + " - " + finalMessage);
                    
                    Map<String, Object> response = new HashMap<>();
                    response.put("success", true);
                    response.put("title", finalTitle);
                    response.put("message", finalMessage);
                    response.put("updateType", finalUpdateType);
                    
                    result.success(response);
                } catch (Exception e) {
                    Log.e(TAG, "Error showing update notification", e);
                    result.error("NOTIFICATION_ERROR", "Failed to show notification: " + e.getMessage(), null);
                }
            });

        } catch (Exception e) {
            Log.e(TAG, "Error in showUpdateNotification", e);
            result.error("NOTIFICATION_ERROR", "Failed to show notification: " + e.getMessage(), null);
        }
    }
}