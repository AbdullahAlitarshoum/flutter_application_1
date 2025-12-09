import 'dart:io';
import 'package:flutter/material.dart';
// removed path_provider import to avoid package resolution issues in this
// environment; use `Directory.systemTemp` for local file storage instead.

void main() {
  runApp(MyApp());
}

/// Simple login system (single-file) with unique page class names to avoid
/// duplicate-definition issues.
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نظام تسجيل الدخول',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/signin',
      routes: {
        '/signin': (_) => AppSignInPage(),
        '/signup': (_) => AppSignUpPage(),
        '/reset': (_) => AppResetPasswordPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/home') {
          final args = settings.arguments;
          if (args is Map<String, String>) {
            return MaterialPageRoute(
              builder: (_) => AppHomePage(
                username: args['username'],
                department: args['department'],
              ),
              settings: settings,
            );
          }
          return MaterialPageRoute(builder: (_) => AppHomePage(), settings: settings);
        }
        return null;
      },
    );
  }
}

/// --- Storage helper ---
class AuthStorage {
  static const String fileName = 'sign_file.txt';

  static Future<File> _localFile() async {
    // Use a temporary directory so the code doesn't depend on
    // `path_provider` being available in the analysis environment.
    final dir = Directory.systemTemp;
    final path = '${dir.path}/$fileName';
    final file = File(path);
    if (!(await file.exists())) await file.create(recursive: true);
    return file;
  }

  static Future<List<String>> _readAllLines() async {
    final f = await _localFile();
    final content = await f.readAsString();
    if (content.trim().isEmpty) return [];
    return content.split('\n').where((s) => s.trim().isNotEmpty).toList();
  }

  static Future<String?> saveNewUser({
    required String username,
    required String password,
    required String department,
  }) async {
    final lines = await _readAllLines();
    final lower = username.trim().toLowerCase();
    for (var line in lines) {
      final parsed = _parseLine(line);
      if (parsed != null && parsed['username']!.toLowerCase() == lower) {
        return 'اسم المستخدم موجود مسبقاً';
      }
    }
    final newLine =
        'username_${username.trim()}, password_${password.trim()}, department_${department.trim()}';
    final file = await _localFile();
    final existing = await file.readAsString();
    await file.writeAsString(existing.trim().isEmpty ? newLine : existing + '\n' + newLine);
    return null;
  }

  static Future<Map<String, String>?> checkValue(String username, String password) async {
    final lines = await _readAllLines();
    final u = username.trim();
    final p = password.trim();
    for (var line in lines) {
      final parsed = _parseLine(line);
      if (parsed == null) continue;
      if (parsed['username'] == u && parsed['password'] == p) return parsed;
    }
    return null;
  }

  static Future<String?> changePassword({
    required String username,
    required String oldPassword,
    required String newPassword,
  }) async {
    final lines = await _readAllLines();
    final u = username.trim();
    final oldp = oldPassword.trim();
    bool found = false;
    for (int i = 0; i < lines.length; i++) {
      final parsed = _parseLine(lines[i]);
      if (parsed == null) continue;
      if (parsed['username'] == u && parsed['password'] == oldp) {
        lines[i] = 'username_${parsed['username']}, password_${newPassword.trim()}, department_${parsed['department']}';
        found = true;
        break;
      }
    }
    if (!found) return 'اسم المستخدم أو كلمة المرور القديمة غير صحيحة';
    final file = await _localFile();
    await file.writeAsString(lines.join('\n'));
    return null;
  }

  static Map<String, String>? _parseLine(String line) {
    try {
      final parts = line.split(',');
      final map = <String, String>{};
      for (var p in parts) {
        final pp = p.trim();
        if (pp.startsWith('username_')) map['username'] = pp.substring('username_'.length);
        if (pp.startsWith('password_')) map['password'] = pp.substring('password_'.length);
        if (pp.startsWith('department_')) map['department'] = pp.substring('department_'.length);
      }
      if (map.containsKey('username') && map.containsKey('password') && map.containsKey('department')) return map;
      return null;
    } catch (e) {
      return null;
    }
  }
}

/// --- Pages (unique names) ---

class AppSignInPage extends StatefulWidget {
  @override
  _AppSignInPageState createState() => _AppSignInPageState();
}

class _AppSignInPageState extends State<AppSignInPage> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _doSignIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();
    if (u.isEmpty || p.isEmpty) {
      setState(() {
        _error = 'الرجاء ملء الحقول';
        _loading = false;
      });
      return;
    }
    final result = await AuthStorage.checkValue(u, p);
    if (result == null) {
      setState(() {
        _error = 'اسم المستخدم أو كلمة المرور خاطئة';
        _loading = false;
      });
      return;
    }
    setState(() => _loading = false);
    Navigator.pushReplacementNamed(context, '/home', arguments: {
      'username': result['username']!,
      //'department': result['department']!,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign In')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _userCtrl, decoration: InputDecoration(labelText: 'الاسم')),
            TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'كلمة المرور'), obscureText: true),
            SizedBox(height: 12),
            if (_error != null) Text(_error!, style: TextStyle(color: Colors.red)),
            SizedBox(height: 12),
            _loading ? CircularProgressIndicator() : ElevatedButton(onPressed: _doSignIn, child: Text('دخول')),
            SizedBox(height: 12),
            TextButton(onPressed: () => Navigator.pushNamed(context, '/signup'), child: Text('تسجيل جديد')),
            TextButton(onPressed: () => Navigator.pushNamed(context, '/reset'), child: Text('تغيير كلمة المرور')),
          ],
        ),
      ),
    );
  }
}

class AppSignUpPage extends StatefulWidget {
  @override
  _AppSignUpPageState createState() => _AppSignUpPageState();
}

class _AppSignUpPageState extends State<AppSignUpPage> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _deptCtrl.dispose();
    super.dispose();
  }

  Future<void> _doSignUp() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    final u = _userCtrl.text.trim();
    final p = _passCtrl.text.trim();
    final d = _deptCtrl.text.trim();
    if (u.isEmpty || p.isEmpty || d.isEmpty) {
      setState(() {
        _message = 'الرجاء ملء جميع الحقول';
        _loading = false;
      });
      return;
    }
    final err = await AuthStorage.saveNewUser(username: u, password: p, department: d);
    if (err != null) {
      setState(() {
        _message = err;
        _loading = false;
      });
      return;
    }
    setState(() {
      _message = 'تم التسجيل بنجاح. سيتم تحويلك لصفحة الدخول.';
      _loading = false;
    });
    await Future.delayed(Duration(milliseconds: 800));
    Navigator.pushReplacementNamed(context, '/signin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _userCtrl, decoration: InputDecoration(labelText: 'الاسم')),
          TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'كلمة المرور'), obscureText: true),
          TextField(controller: _deptCtrl, decoration: InputDecoration(labelText: 'التخصص')),
          SizedBox(height: 12),
          if (_message != null) Text(_message!, style: TextStyle(color: _message!.startsWith('تم') ? Colors.green : Colors.red)),
          SizedBox(height: 12),
          _loading ? CircularProgressIndicator() : ElevatedButton(onPressed: _doSignUp, child: Text('تسجيل')),
        ]),
      ),
    );
  }
}

class AppHomePage extends StatelessWidget {
  final String? username;
  final String? department;

  AppHomePage({this.username, this.department});

  @override
  Widget build(BuildContext context) {
    final name = username ?? 'المستخدم';
    final dept = department ?? '';
    return Scaffold(
      appBar: AppBar(title: Text('Home'), actions: [
        IconButton(icon: Icon(Icons.logout), onPressed: () => Navigator.pushReplacementNamed(context, '/signin'))
      ]),
      body: Center(child: Text('مرحبا، $name${dept.isNotEmpty ? ' (التخصص: $dept)' : ''} !', style: TextStyle(fontSize: 20))),
    );
  }
}

class AppResetPasswordPage extends StatefulWidget {
  @override
  _AppResetPasswordPageState createState() => _AppResetPasswordPageState();
}

class _AppResetPasswordPageState extends State<AppResetPasswordPage> {
  final _userCtrl = TextEditingController();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  String? _message;
  bool _loading = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _oldCtrl.dispose();
    _newCtrl.dispose();
    super.dispose();
  }

  Future<void> _doReset() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    final u = _userCtrl.text.trim();
    final oldp = _oldCtrl.text.trim();
    final newp = _newCtrl.text.trim();
    if (u.isEmpty || oldp.isEmpty || newp.isEmpty) {
      setState(() {
        _message = 'الرجاء ملء جميع الحقول';
        _loading = false;
      });
      return;
    }
    final check = await AuthStorage.checkValue(u, oldp);
    if (check == null) {
      setState(() {
        _message = 'اسم المستخدم أو كلمة المرور القديمة غير صحيحة';
        _loading = false;
      });
      return;
    }
    final err = await AuthStorage.changePassword(username: u, oldPassword: oldp, newPassword: newp);
    if (err != null) {
      setState(() {
        _message = err;
        _loading = false;
      });
      return;
    }
    setState(() {
      _message = 'تم تغيير كلمة المرور بنجاح';
      _loading = false;
    });
    await Future.delayed(Duration(milliseconds: 700));
    Navigator.pushReplacementNamed(context, '/signin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reset Password')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: _userCtrl, decoration: InputDecoration(labelText: 'الاسم')),
          TextField(controller: _oldCtrl, decoration: InputDecoration(labelText: 'كلمة المرور القديمة'), obscureText: true),
          TextField(controller: _newCtrl, decoration: InputDecoration(labelText: 'كلمة المرور الجديدة'), obscureText: true),
          SizedBox(height: 12),
          if (_message != null) Text(_message!, style: TextStyle(color: _message!.startsWith('تم') ? Colors.green : Colors.red)),
          SizedBox(height: 12),
          _loading ? CircularProgressIndicator() : ElevatedButton(onPressed: _doReset, child: Text('تغيير كلمة المرور')),
        ]),
      ),
    );
  }
}
