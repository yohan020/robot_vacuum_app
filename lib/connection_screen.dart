import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:robot_vacuum/control_screen.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final String _targetDeviceName = 'ES_LYH54'; //추후 이부분 수정
  BluetoothConnection? _connection;

  Future<bool> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();

    if (statuses[Permission.bluetoothScan]!.isGranted &&
        statuses[Permission.bluetoothConnect]!.isGranted) {
      return true;
    } else {
      _showPermissionDeniedDialog();
      return false;
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('권한 필요'),
          content: const Text('블루투스 연결을 위해 권한이 필요합니다. 설정에서 권한을 허용해주세요.'),
          actions: <Widget>[
            TextButton(
              child: const Text('설정으로 이동'),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('취소'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _connectToDevice() async {
    bool permissionsGranted = await _requestPermissions();
    if (!permissionsGranted) {
      return;
    }

    try {
      List<BluetoothDevice> devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      print('Bonded devices: ${devices.map((d) => '${d.name} (${d.address})').toList()}');

      BluetoothDevice? targetDevice;
      for (final device in devices) {
        if (device.name == _targetDeviceName) {
          targetDevice = device;
          break;
        }
      }

      if (targetDevice != null) {
        print('Target device found: ${targetDevice.name}');
        _connection = await BluetoothConnection.toAddress(targetDevice.address);
        print('Connection established.');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ControlScreen(connection: _connection!),
          ),
        );
      } else {
        print('Target device not found in bonded devices list.');
        _showDeviceNotFoundDialog();
      }
    } catch (e) {
      print('Error during connection: $e');
      _showDeviceNotFoundDialog();
    }
  }

  void _showDeviceNotFoundDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('연결 실패'),
          content: const Text('블루투스 장치를 찾을 수 없거나 페어링되지 않았습니다.'),
          actions: <Widget>[
            TextButton(
              child: const Text('확인'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('블루투스 연결'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: _connectToDevice,
          child: const Text('연결 확인'),
        ),
      ),
    );
  }
}
