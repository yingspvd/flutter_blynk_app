import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(home: BlynkControlApp()));

class BlynkControlApp extends StatefulWidget {
  const BlynkControlApp({super.key});

  @override
  _BlynkControlAppState createState() => _BlynkControlAppState();
}

class _BlynkControlAppState extends State<BlynkControlApp> {
  // แทนที่ด้วยข้อมูลของคุณจาก Blynk Dashboard
  final String authToken = "I2jPmb4oelpaQT-ZMP22xCXZvL_L7Loh";
  final String baseUrl =
      "https://sgp1.blynk.cloud/external/api"; // เช็ค Server Region ของคุณ (เช่น sgp1, fra1)

  String sensorData = "N/A";

  // ฟังก์ชันสำหรับส่งคำสั่งไปควบคุม (Write Data)
  Future<void> updateDeviceStatus(String pin, int value) async {
    // ตรวจสอบ URL อีกครั้งว่าไม่มีเว้นวรรคปน
    final String urlString =
        'https://sgp1.blynk.cloud/external/api/update?token=$authToken&$pin=$value';
    final url = Uri.parse(urlString.trim());

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        print("สำเร็จ!");
      } else {
        print("Server ตอบกลับมาเป็น Error: ${response.statusCode}");
      }
    } on SocketException catch (e) {
      print("ไม่มีการเชื่อมต่ออินเทอร์เน็ต หรือ DNS มีปัญหา: $e");
    } catch (e) {
      print("เกิดข้อผิดพลาด: $e");
    }
  }

  // ฟังก์ชันสำหรับดึงข้อมูลจาก Sensor (Read Data)
  Future<void> getSensorData(String pin) async {
    final url = Uri.parse('$baseUrl/get?token=$authToken&$pin');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          sensorData =
              response.body; // ข้อมูลที่ได้จะเป็น String ของค่า Pin นั้นๆ
        });
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Blynk IoT Controller")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Sensor Value: $sensorData",
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => getSensorData("V2"), // สมมติ V2 คือค่า Sensor
              child: const Text("Refresh Sensor"),
            ),
            const Divider(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => updateDeviceStatus("V1", 1), // เปิดไฟ
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text("ON (V1)"),
                ),
                ElevatedButton(
                  onPressed: () => updateDeviceStatus("V1", 0), // ปิดไฟ
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text("OFF (V1)"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
