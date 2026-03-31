import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Navigasyon Uygulaması',
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  void cikisYap() {
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('Home Page', style: TextStyle(color: Colors.black)),
        centerTitle: true,
      ),
      body: Center(
        child: Text('Welcome to the Application!', style: TextStyle(fontSize: 20)),
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }
}

class UserInfo {
  String? firstName;
  String? lastName;
  String? gender;
  String? university;
  String? department;
  String? classYear;
  String? email;
  String? phone;
  String? address;

  UserInfo();
}

Route createRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}

class Form1PersonalInfo extends StatefulWidget {
  @override
  _Form1PersonalInfoState createState() => _Form1PersonalInfoState();
}

class _Form1PersonalInfoState extends State<Form1PersonalInfo> {
  final _formKey = GlobalKey<FormState>();
  final userInfo = UserInfo();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('Form 1: Personal Information', style: TextStyle(color: Colors.black)),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'First Name'),
                onSaved: (value) => userInfo.firstName = value,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Last Name'),
                onSaved: (value) => userInfo.lastName = value,
              ),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Gender'),
                items: ['Male', 'Female', 'Other'].map((String value) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) => userInfo.gender = value,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  _formKey.currentState?.save();
                  Navigator.push(
                    context,
                    createRoute(Form2EducationInfo(userInfo: userInfo)),
                  );
                },
                child: Text('Next'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }
}

class Form2EducationInfo extends StatefulWidget {
  final UserInfo userInfo;
  Form2EducationInfo({required this.userInfo});

  @override
  _Form2EducationInfoState createState() => _Form2EducationInfoState();
}

class _Form2EducationInfoState extends State<Form2EducationInfo> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('Form 2: Education Information', style: TextStyle(color: Colors.black)),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'University Name'),
                onSaved: (value) => widget.userInfo.university = value,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Department'),
                onSaved: (value) => widget.userInfo.department = value,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Class'),
                onSaved: (value) => widget.userInfo.classYear = value,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  _formKey.currentState?.save();
                  Navigator.push(
                    context,
                    createRoute(Form3ContactInfo(userInfo: widget.userInfo)),
                  );
                },
                child: Text('Next'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }
}

class Form3ContactInfo extends StatefulWidget {
  final UserInfo userInfo;
  Form3ContactInfo({required this.userInfo});

  @override
  _Form3ContactInfoState createState() => _Form3ContactInfoState();
}

class _Form3ContactInfoState extends State<Form3ContactInfo> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('Form 3: Contact Information', style: TextStyle(color: Colors.black)),
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Email'),
                onSaved: (value) => widget.userInfo.email = value,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Phone Number'),
                onSaved: (value) => widget.userInfo.phone = value,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Home Address'),
                onSaved: (value) => widget.userInfo.address = value,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  _formKey.currentState?.save();

                  try {
                    await FirebaseFirestore.instance.collection('userInfo').add({
                      'firstName': widget.userInfo.firstName,
                      'lastName': widget.userInfo.lastName,
                      'gender': widget.userInfo.gender,
                      'university': widget.userInfo.university,
                      'department': widget.userInfo.department,
                      'classYear': widget.userInfo.classYear,
                      'email': widget.userInfo.email,
                      'phone': widget.userInfo.phone,
                      'address': widget.userInfo.address,
                      'timestamp': FieldValue.serverTimestamp(),
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Bilgiler başarıyla kaydedildi!')),
                    );

                    Navigator.pushReplacement(
                      context,
                      createRoute(SummaryPage(userInfo: widget.userInfo)),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata oluştu: $e')),
                    );
                  }
                },
                child: Text('Submit'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }
}

class SummaryPage extends StatelessWidget {
  final UserInfo userInfo;

  SummaryPage({required this.userInfo});

  Widget buildCard(String title, Map<String, String?> contentMap) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                )),
            SizedBox(height: 10),
            ...contentMap.entries.map(
              (entry) => Text('${entry.key}: ${entry.value ?? "-"}'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Summary', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.blue,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            buildCard("Personal Information", {
              "First Name": userInfo.firstName,
              "Last Name": userInfo.lastName,
              "Gender": userInfo.gender,
            }),
            buildCard("Education Information", {
              "University": userInfo.university,
              "Department": userInfo.department,
              "Class Year": userInfo.classYear,
            }),
            buildCard("Contact Information", {
              "Email": userInfo.email,
              "Phone": userInfo.phone,
              "Address": userInfo.address,
            }),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(),
    );
  }
}

class BottomNavBar extends StatelessWidget {
  void cikisYap() {
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.blue,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          TextButton.icon(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => Form1PersonalInfo()),
                (route) => false,
              );
            },
            icon: Icon(Icons.person, color: Colors.white),
            label: Text('My Profile', style: TextStyle(color: Colors.white)),
          ),
          TextButton.icon(
            onPressed: cikisYap,
            icon: Icon(Icons.exit_to_app, color: Colors.white),
            label: Text('Exit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
