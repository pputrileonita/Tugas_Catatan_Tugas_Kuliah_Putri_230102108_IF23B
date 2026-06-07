import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final firestore = FirebaseFirestore.instance;

  final matkulController = TextEditingController();
  final tugasController = TextEditingController();
  final deadlineController = TextEditingController();

  void simpanData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (matkulController.text.isEmpty ||
        tugasController.text.isEmpty ||
        deadlineController.text.isEmpty) {
      return;
    }

    await firestore.collection("tugas_kuliah").add({
      "namaMatkul": matkulController.text,
      "namaTugas": tugasController.text,
      "deadline": deadlineController.text,
      "email": user?.email,
      "createdAt": Timestamp.now(),
    });

    matkulController.clear();
    tugasController.clear();
    deadlineController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Catatan Tugas Kuliah"),
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Input Tugas Kuliah",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: matkulController,
              decoration: const InputDecoration(
                labelText: "Mata Kuliah",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: tugasController,
              decoration: const InputDecoration(
                labelText: "Nama Tugas",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: deadlineController,
              decoration: const InputDecoration(
                labelText: "Deadline",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: simpanData,
              child: const Text("Simpan Tugas"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection("tugas_kuliah")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data =
                          docs[index].data() as Map<String, dynamic>;

                      return Card(
                        child: ListTile(
                          title: Text(data["namaTugas"] ?? ""),
                          subtitle: Text(
                            "Mata Kuliah: ${data["namaMatkul"]}\nDeadline: ${data["deadline"]}",
                          ),
                        ),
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