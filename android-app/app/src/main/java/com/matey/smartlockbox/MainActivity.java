package com.matey.smartlockbox;

import android.Manifest;
import android.annotation.SuppressLint;
import android.app.Activity;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothGattCallback;
import android.bluetooth.BluetoothGattCharacteristic;
import android.bluetooth.BluetoothGattDescriptor;
import android.bluetooth.BluetoothGattService;
import android.bluetooth.BluetoothManager;
import android.bluetooth.BluetoothProfile;
import android.bluetooth.le.BluetoothLeScanner;
import android.bluetooth.le.ScanCallback;
import android.bluetooth.le.ScanResult;
import android.bluetooth.le.ScanSettings;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.ParcelUuid;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONObject;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class MainActivity extends Activity {

    private static final UUID BLE_SVC_UUID  = UUID.fromString("6e400001-b5a3-f393-e0a9-e50e24dcca9e");
    private static final UUID BLE_RX_UUID   = UUID.fromString("6e400002-b5a3-f393-e0a9-e50e24dcca9e");
    private static final UUID BLE_TX_UUID   = UUID.fromString("6e400003-b5a3-f393-e0a9-e50e24dcca9e");
    private static final UUID CCCD_UUID     = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb");

    private static final int REQ_BLE_PERMS  = 1001;
    private static final int REQ_ENABLE_BT  = 1002;
    private static final int REQ_FILE_PICK  = 1003;

    private final Handler mainHandler = new Handler(Looper.getMainLooper());
    private WebView webView;
    private ValueCallback<Uri[]> fileCallback;

    private BluetoothAdapter btAdapter;
    private BluetoothLeScanner leScanner;
    private BluetoothGatt activeGatt;
    private BluetoothGattCharacteristic rxChar;
    private BluetoothGattCharacteristic txChar;
    private boolean scanning = false;
    private boolean bleConnected = false;
    private String connectedName = "SmartLockbox";

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        BluetoothManager btMgr = (BluetoothManager) getSystemService(Context.BLUETOOTH_SERVICE);
        if (btMgr != null) btAdapter = btMgr.getAdapter();

        webView = new WebView(this);
        webView.setBackgroundColor(0xFF0F0D0B);
        setContentView(webView);

        WebSettings ws = webView.getSettings();
        ws.setJavaScriptEnabled(true);
        ws.setDomStorageEnabled(true);
        ws.setAllowFileAccess(true);
        ws.setAllowFileAccessFromFileURLs(true);
        ws.setAllowUniversalAccessFromFileURLs(true);
        ws.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);

        webView.addJavascriptInterface(new BleBridge(), "AndroidBLE");
        webView.setWebViewClient(new WebViewClient());
        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public boolean onShowFileChooser(WebView view, ValueCallback<Uri[]> cb, FileChooserParams params) {
                if (fileCallback != null) fileCallback.onReceiveValue(null);
                fileCallback = cb;
                try {
                    startActivityForResult(params.createIntent(), REQ_FILE_PICK);
                    return true;
                } catch (Exception e) {
                    fileCallback = null;
                    return false;
                }
            }
        });

        webView.loadUrl("file:///android_asset/index.html");
    }

    @Override
    public void onBackPressed() {
        if (webView != null && webView.canGoBack()) {
            webView.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    protected void onDestroy() {
        stopBleScan();
        disconnectGatt();
        super.onDestroy();
    }

    private void evalJs(String js) {
        mainHandler.post(() -> {
            if (webView != null) {
                webView.evaluateJavascript(js, null);
            }
        });
    }

    private void notifyJsError(String msg) {
        evalJs("if(window._onAndroidBleError)window._onAndroidBleError(" + JSONObject.quote(msg) + ");");
    }

    private void notifyJsConnected(String name) {
        evalJs("if(window._onAndroidBleConnected)window._onAndroidBleConnected(" + JSONObject.quote(name) + ");");
    }

    private void notifyJsDisconnected() {
        evalJs("if(window._onAndroidBleDisconnected)window._onAndroidBleDisconnected();");
    }

    private void notifyJsData(String txt) {
        evalJs("if(window._onAndroidBleNotify)window._onAndroidBleNotify(" + JSONObject.quote(txt) + ");");
    }

    private boolean hasBlePermissions() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) == PackageManager.PERMISSION_GRANTED
                && checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED;
        }
        return checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED;
    }

    private void requestBlePermissions() {
        List<String> perms = new ArrayList<>();
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            perms.add(Manifest.permission.BLUETOOTH_SCAN);
            perms.add(Manifest.permission.BLUETOOTH_CONNECT);
        } else {
            perms.add(Manifest.permission.ACCESS_FINE_LOCATION);
        }
        requestPermissions(perms.toArray(new String[0]), REQ_BLE_PERMS);
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQ_BLE_PERMS) {
            if (hasBlePermissions()) {
                startScanAndConnect();
            } else {
                notifyJsError("未授予蓝牙/位置权限，请在系统设置中允许后重试");
            }
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == REQ_ENABLE_BT) {
            if (resultCode == RESULT_OK) {
                startScanAndConnect();
            } else {
                notifyJsError("蓝牙未开启，无法扫描设备");
            }
        } else if (requestCode == REQ_FILE_PICK) {
            if (fileCallback != null) {
                Uri[] res = (resultCode == RESULT_OK && data != null && data.getData() != null)
                        ? new Uri[]{data.getData()}
                        : null;
                fileCallback.onReceiveValue(res);
                fileCallback = null;
            }
        }
    }

    @SuppressLint("MissingPermission")
    private void startScanAndConnect() {
        if (btAdapter == null) {
            notifyJsError("本机不支持蓝牙");
            return;
        }
        if (!hasBlePermissions()) {
            requestBlePermissions();
            return;
        }
        if (!btAdapter.isEnabled()) {
            startActivityForResult(new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE), REQ_ENABLE_BT);
            return;
        }

        stopBleScan();
        disconnectGatt();

        leScanner = btAdapter.getBluetoothLeScanner();
        if (leScanner == null) {
            notifyJsError("蓝牙扫描器不可用，请确认手机蓝牙已开启");
            return;
        }

        scanning = true;
        ScanSettings settings = new ScanSettings.Builder()
                .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
                .build();
        leScanner.startScan(null, settings, scanCallback);

        mainHandler.postDelayed(() -> {
            if (scanning) {
                stopBleScan();
                notifyJsError("10 秒内未搜到 SmartLockbox 设备，请确认锁盒已开机且未被其他设备占线");
            }
        }, 10000);
    }

    @SuppressLint("MissingPermission")
    private void stopBleScan() {
        if (scanning && leScanner != null && hasBlePermissions()) {
            try { leScanner.stopScan(scanCallback); } catch (Exception ignored) {}
        }
        scanning = false;
    }

    @SuppressLint("MissingPermission")
    private void disconnectGatt() {
        bleConnected = false;
        rxChar = null;
        txChar = null;
        if (activeGatt != null) {
            try { activeGatt.disconnect(); } catch (Exception ignored) {}
            try { activeGatt.close(); } catch (Exception ignored) {}
            activeGatt = null;
        }
    }

    private final ScanCallback scanCallback = new ScanCallback() {
        @SuppressLint("MissingPermission")
        @Override
        public void onScanResult(int callbackType, ScanResult result) {
            if (!scanning || result == null || result.getDevice() == null) return;
            BluetoothDevice dev = result.getDevice();
            String name = dev.getName();
            boolean matchName = (name != null && name.startsWith("SmartLockbox"));
            boolean matchUuid = false;
            if (result.getScanRecord() != null && result.getScanRecord().getServiceUuids() != null) {
                for (ParcelUuid pu : result.getScanRecord().getServiceUuids()) {
                    if (BLE_SVC_UUID.equals(pu.getUuid())) {
                        matchUuid = true;
                        break;
                    }
                }
            }
            if (!matchName && !matchUuid) return;

            stopBleScan();
            connectedName = (name != null && !name.isEmpty()) ? name : "SmartLockbox";
            activeGatt = dev.connectGatt(MainActivity.this, false, gattCallback, BluetoothDevice.TRANSPORT_LE);
        }

        @Override
        public void onScanFailed(int errorCode) {
            stopBleScan();
            notifyJsError("蓝牙扫描启动失败 (code=" + errorCode + ")");
        }
    };

    private final BluetoothGattCallback gattCallback = new BluetoothGattCallback() {
        @SuppressLint("MissingPermission")
        @Override
        public void onConnectionStateChange(BluetoothGatt gatt, int status, int newState) {
            if (newState == BluetoothProfile.STATE_CONNECTED) {
                if (!gatt.requestMtu(512)) {
                    gatt.discoverServices();
                }
            } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                boolean wasConnected = bleConnected;
                bleConnected = false;
                rxChar = null;
                txChar = null;
                try { gatt.close(); } catch (Exception ignored) {}
                if (activeGatt == gatt) activeGatt = null;
                if (wasConnected) {
                    notifyJsDisconnected();
                } else {
                    notifyJsError("蓝牙连接断开 (status=" + status + ")");
                }
            }
        }

        @SuppressLint("MissingPermission")
        @Override
        public void onMtuChanged(BluetoothGatt gatt, int mtu, int status) {
            gatt.discoverServices();
        }

        @SuppressLint("MissingPermission")
        @Override
        public void onServicesDiscovered(BluetoothGatt gatt, int status) {
            if (status != BluetoothGatt.GATT_SUCCESS) {
                notifyJsError("发现蓝牙服务失败 (" + status + ")");
                return;
            }
            BluetoothGattService svc = gatt.getService(BLE_SVC_UUID);
            if (svc == null) {
                notifyJsError("未找到锁盒蓝牙服务 (6e400001)");
                return;
            }
            rxChar = svc.getCharacteristic(BLE_RX_UUID);
            txChar = svc.getCharacteristic(BLE_TX_UUID);
            if (rxChar == null || txChar == null) {
                notifyJsError("蓝牙特征值缺失");
                return;
            }
            gatt.setCharacteristicNotification(txChar, true);
            BluetoothGattDescriptor cccd = txChar.getDescriptor(CCCD_UUID);
            if (cccd != null) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    gatt.writeDescriptor(cccd, BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE);
                } else {
                    cccd.setValue(BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE);
                    gatt.writeDescriptor(cccd);
                }
            } else {
                bleConnected = true;
                notifyJsConnected(connectedName);
            }
        }

        @Override
        public void onDescriptorWrite(BluetoothGatt gatt, BluetoothGattDescriptor descriptor, int status) {
            bleConnected = true;
            notifyJsConnected(connectedName);
        }

        @Override
        public void onCharacteristicChanged(BluetoothGatt gatt, BluetoothGattCharacteristic ch) {
            byte[] val = ch.getValue();
            if (val != null && val.length > 0) {
                notifyJsData(new String(val, StandardCharsets.UTF_8));
            }
        }

        @Override
        public void onCharacteristicChanged(BluetoothGatt gatt, BluetoothGattCharacteristic ch, byte[] value) {
            if (value != null && value.length > 0) {
                notifyJsData(new String(value, StandardCharsets.UTF_8));
            }
        }
    };

    public class BleBridge {
        @JavascriptInterface
        public void connect() {
            mainHandler.post(() -> startScanAndConnect());
        }

        @JavascriptInterface
        public void disconnect() {
            mainHandler.post(() -> {
                stopBleScan();
                disconnectGatt();
                notifyJsDisconnected();
            });
        }

        @SuppressLint("MissingPermission")
        @JavascriptInterface
        public boolean write(String text) {
            if (!bleConnected || activeGatt == null || rxChar == null || !hasBlePermissions()) {
                return false;
            }
            byte[] bytes = text.getBytes(StandardCharsets.UTF_8);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                int r = activeGatt.writeCharacteristic(rxChar, bytes, BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT);
                return r == 0;
            } else {
                rxChar.setWriteType(BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT);
                rxChar.setValue(bytes);
                return activeGatt.writeCharacteristic(rxChar);
            }
        }
    }
}
