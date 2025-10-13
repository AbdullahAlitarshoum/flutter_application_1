import 'package:flutter/material.dart';

void main() {
  runApp(const TasbihApp());
}

class TasbihApp extends StatelessWidget {
  const TasbihApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مسبحة رقمية',
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const TasbihScreen(),
    );
  }
}

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  int alhamdulillahCount = 0;
  int subhanallahCount = 0;
  int allahuAkbarCount = 0;

  void _incrementCount(String tasbihType) {
    setState(() {
      if (tasbihType == 'alhamdulillah' && alhamdulillahCount < 33) {
        alhamdulillahCount++;
      } else if (tasbihType == 'subhanallah' && subhanallahCount < 33) {
        subhanallahCount++;
      } else if (tasbihType == 'allahuAkbar' && allahuAkbarCount < 33) {
        allahuAkbarCount++;
      }
    });
  }

  void _resetCounts() {
    setState(() {
      alhamdulillahCount = 0;
      subhanallahCount = 0;
      allahuAkbarCount = 0;
    });
  }

  Widget _buildTasbihButton(String text, int count, String tasbihType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(200, 80),
          textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          backgroundColor: Colors.tealAccent[700],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: count < 33 ? () => _incrementCount(tasbihType) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text),
            const SizedBox(height: 5),
            
            Text('$count', style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مسبحة رقمية'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _buildTasbihButton('سبحان الله', subhanallahCount, 'subhanallah'),
            _buildTasbihButton('الحمد لله', alhamdulillahCount, 'alhamdulillah'),
            _buildTasbihButton('الله أكبر', allahuAkbarCount, 'allahuAkbar'),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(180, 50),
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: _resetCounts,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة تعيين'),
            ),
          ],
        ),
      ),
    );
  }
}
