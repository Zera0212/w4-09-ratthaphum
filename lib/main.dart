import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Snack List',
      theme: ThemeData(useMaterial3: true),
      home: const SnackHome(),
    );
  }
}

class SnackHome extends StatefulWidget {
  const SnackHome({super.key});

  @override
  State<SnackHome> createState() => _SnackHomeState();
}

class _SnackHomeState extends State<SnackHome> {
  final nameCtrl = TextEditingController();
  final typeCtrl = TextEditingController();
  final priceCtrl = TextEditingController();

  void addSnack() async {
    if (nameCtrl.text.isEmpty) return;

    await FirebaseFirestore.instance.collection("snacks").add({
      "snackName": nameCtrl.text,
      "snackType": typeCtrl.text,
      "snackPrice": priceCtrl.text,
      "createdAt": FieldValue.serverTimestamp(),
    });

    nameCtrl.clear();
    typeCtrl.clear();
    priceCtrl.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("บันทึกแล้ว")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Snack List")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(hintText: "ชื่อขนม"),
            ),
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(hintText: "ประเภท"),
            ),
            TextField(
              controller: priceCtrl,
              decoration: const InputDecoration(hintText: "ราคา"),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: addSnack,
              child: const Text("บันทึก"),
            ),

            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance.collection("snacks").snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final item = docs[index].data();
                      return ListTile(
                        title: Text(item['snackName'] ?? ''),
                        subtitle: Text("${item['snackType'] ?? ''} - ฿${item['snackPrice'] ?? ''}"),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
