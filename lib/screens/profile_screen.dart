import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../db/db_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final db = DBHelper();
  File? image;
  String name = '';

  Future<void> pickImage() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      image = File(picked.path);
      await db.saveUser(name, picked.path);
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    final user = await db.getUser();
    if (user != null) {
      name = user['name'];
      if (user['image'] != null) {
        image = File(user['image']);
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Column(
        children: [
          const SizedBox(height: 20),
          GestureDetector(
            onTap: pickImage,
            child: CircleAvatar(
              radius: 50,
              backgroundImage: image != null ? FileImage(image!) : null,
              child: image == null ? const Icon(Icons.camera_alt) : null,
            ),
          ),
          const SizedBox(height: 10),
          Text(name.isEmpty ? 'User' : name,
              style: const TextStyle(fontSize: 20)),
          const Divider(),
          const Text('Completed Tasks'),
          Expanded(
            child: FutureBuilder(
              future: db.getDoneTasks(),
              builder: (_, snapshot) {
                if (!snapshot.hasData) return Container();
                final tasks =
                    snapshot.data as List<Map<String, dynamic>>;
                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (_, i) =>
                      ListTile(title: Text(tasks[i]['title'])),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
