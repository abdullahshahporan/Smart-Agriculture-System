import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'loader_screen.dart';
import 'main_screen.dart';

class FirstTimeScreen extends StatefulWidget {
  @override
  _FirstTimeScreenState createState() => _FirstTimeScreenState();
}

class _FirstTimeScreenState extends State<FirstTimeScreen> {
  @override
  void initState() {
    super.initState();
    _askLanguage();
  }

  void _askLanguage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Select Language"),
            content: Row(
              children: <Widget>[
                ElevatedButton(
                  onPressed: () {
                    Provider.of<LanguageProvider>(context, listen: false).setLanguage('en');
                    _askNotificationPermission();
                    Navigator.of(context).pop();
                  },
                  child: Text("English"),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    Provider.of<LanguageProvider>(context, listen: false).setLanguage('bn');
                    _askNotificationPermission();
                    Navigator.of(context).pop();
                  },
                  child: Text("বাংলা"),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Future<void> _askNotificationPermission() async {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoaderScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Initializing...'),
      ),
    );
  }
}
