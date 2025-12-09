import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});
  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  TextEditingController _controller1 = TextEditingController();
  TextEditingController _controller2 = TextEditingController();
  void _logon() {
    setState(() {
      _controller2.text = _controller1.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextField(
            controller: _controller1,
            decoration: InputDecoration(label: Text('Enter the name')),
          ),
          TextField(
            controller: _controller2,
            decoration: InputDecoration(label: Text('the name')),
          ),
          ElevatedButton(
            onPressed: () {
              _logon();
            },
            child: Text('submit'),
          ),

          Icon(Icons.home,size: 30,color: Colors.grey,),
          SizedBox(height: 20,),
          Text('الرئيسية',style: TextStyle(fontSize: 24,color: Colors.grey),)
        ],
      ),
    );
  }
}
