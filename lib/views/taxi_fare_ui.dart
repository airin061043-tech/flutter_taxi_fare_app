import 'package:material_ui/material_ui.dart';

class TaxiFareUi extends StatefulWidget {
  const TaxiFareUi({super.key});

  @override
  State<TaxiFareUi> createState() => _TaxiFareUiState();
}

class _TaxiFareUiState extends State<TaxiFareUi> {
  // 1. ตัวแปรควบคุมช่องกรอกข้อความ (Controller) และเก็บผลลัพธ์ค่าโดยสาร
  final TextEditingController _distanceCtrl = TextEditingController();
  final TextEditingController _trafficTimeCtrl = TextEditingController();

  double _totalFare = 0.0;

  @override
  void dispose() {
    _distanceCtrl.dispose();
    _trafficTimeCtrl.dispose();
    super.dispose();
  }

  // 2. ฟังก์ชันแสดงแถบแจ้งเตือน (SnackBar) ด้านล่างหน้าจอเมื่อกรอกข้อมูลไม่ถูกต้อง
  void _showWarningSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color.fromARGB(255, 244, 54, 155),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // 3. สูตรคำนวณค่าโดยสารตามระยะทาง
  double _calculateDistanceFare(double distance) {
    double fare = 35.0;
    if (distance <= 1) {
      return fare;
    }

    double remaining = distance - 1;

    final double tier1 = remaining.clamp(0.0, 9.0).toDouble();
    fare += tier1 * 6.50;
    remaining -= tier1;

    final double tier2 = remaining.clamp(0.0, 10.0).toDouble();
    fare += tier2 * 7.00;
    remaining -= tier2;

    final double tier3 = remaining.clamp(0.0, 20.0).toDouble();
    fare += tier3 * 8.00;
    remaining -= tier3;

    final double tier4 = remaining.clamp(0.0, 20.0).toDouble();
    fare += tier4 * 8.50;
    remaining -= tier4;

    final double tier5 = remaining.clamp(0.0, 20.0).toDouble();
    fare += tier5 * 9.00;
    remaining -= tier5;

    if (remaining > 0) {
      fare += remaining * 10.50;
    }

    return fare;
  }

  // 4. ฟังก์ชันเมื่อกดปุ่ม "คำนวณค่าโดยสาร"
  void _calculateFare() {
    FocusScope.of(context).unfocus();
    final String distanceText = _distanceCtrl.text.trim();
    final String trafficText = _trafficTimeCtrl.text.trim();

    if (distanceText.isEmpty) {
      _showWarningSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    final double? distance = double.tryParse(distanceText);
    if (distance == null || distance < 0) {
      _showWarningSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    double trafficMinutes = 0;
    if (trafficText.isNotEmpty) {
      final double? parsedTraffic = double.tryParse(trafficText);
      if (parsedTraffic == null || parsedTraffic < 0) {
        _showWarningSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
        return;
      }
      trafficMinutes = parsedTraffic;
    }

    final double distanceFare = _calculateDistanceFare(distance);
    final double trafficFare = trafficMinutes * 3.0;

    setState(() {
      _totalFare = distanceFare + trafficFare;
    });
  }

  // 5. ฟังก์ชันเมื่อกดปุ่ม "ยกเลิก"
  void _resetForm() {
    FocusScope.of(context).unfocus();
    setState(() {
      _distanceCtrl.clear();
      _trafficTimeCtrl.clear();
      _totalFare = 0.0;
    });
  }

  // 6. ส่วนออกแบบหน้าตา UI ของหน้าจอ
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 249, 63, 125),
        elevation: 0,
        title: const Text(
          'Taxi Fare',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 170,
                  height: 170,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'คำนวณค่าโดยสารแท็กซี่',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ระยะทาง (กิโลเมตร) 🦽',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _distanceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'กรุณากรอกระยะทาง',
                  hintStyle: const TextStyle(color: Colors.black54),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color.fromARGB(255, 255, 7, 147),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'เวลารถติด (นาที) ⌛',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _trafficTimeCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'กรุณากรอกเวลารถติด',
                  hintStyle: const TextStyle(color: Colors.black54),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color.fromARGB(255, 255, 7, 147),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ปุ่มคำนวณค่าโดยสาร (สีเหลือง)
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _calculateFare,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 249, 63, 125),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'คำนวณค่าโดยสาร',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ปุ่มยกเลิก / ล้างข้อมูล (สีเทา)
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _resetForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9E9E9E),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'ยกเลิก',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // กล่องแสดงผลค่าโดยสาร (สีเหลืองอ่อน)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 22,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEB3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'ค่าโดยสารแท็กซี่',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _totalFare.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Color(0xFFF44336),
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'บาท',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}