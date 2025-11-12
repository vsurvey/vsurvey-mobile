import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

class TestConnection extends StatefulWidget {
  @override
  _TestConnectionState createState() => _TestConnectionState();
}

class _TestConnectionState extends State<TestConnection> {
  String connectionStatus = 'Testing...';

  @override
  void initState() {
    super.initState();
    testConnection();
  }

  Future<void> testConnection() async {
    try {
      // Test Firestore connection
      final firestore = FirebaseFirestore.instance;
      
      // Try to read from a collection (this will test the connection)
      await firestore.collection('test').limit(1).get();
      
      setState(() {
        connectionStatus = '✅ Database Connected Successfully!\nProject: ${Firebase.app().options.projectId}';
      });
    } catch (e) {
      setState(() {
        connectionStatus = '❌ Connection Failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Database Connection Test')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            connectionStatus,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}