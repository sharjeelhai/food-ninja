import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthDebugScreen extends StatelessWidget {
  const AuthDebugScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auth Debug')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final firebaseUser = FirebaseAuth.instance.currentUser;

            return ListView(
              children: [
                _buildSection('Provider State', [
                  _buildRow('Authenticated', '${authProvider.isAuthenticated}'),
                  _buildRow(
                      'User Name', authProvider.currentUser?.name ?? 'null',),
                  _buildRow(
                      'User Email', authProvider.currentUser?.email ?? 'null',),
                  _buildRow(
                      'User UID', authProvider.currentUser?.uid ?? 'null',),
                  _buildRow('Loading', '${authProvider.isLoading}'),
                  _buildRow('Error', authProvider.errorMessage ?? 'null'),
                ]),
                const SizedBox(height: 20),
                _buildSection('Firebase Auth', [
                  _buildRow('Current User', firebaseUser?.email ?? 'null'),
                  _buildRow('UID', firebaseUser?.uid ?? 'null'),
                  _buildRow('Email Verified', '${firebaseUser?.emailVerified}'),
                ]),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    final uid = firebaseUser?.uid;
                    if (uid != null) {
                      final doc = await FirebaseFirestore.instance
                          .collection('users')
                          .doc(uid)
                          .get();

                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Firestore Document'),
                          content: Text(doc.exists
                              ? doc.data().toString()
                              : 'Document not found',),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                  child: const Text('Check Firestore Document'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    await authProvider.signOut();
                    Navigator.of(context).pushReplacementNamed('/login');
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Sign Out'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}

extension on Object? {
  get currentUser => null;

  get isLoading => null;

  get errorMessage => null;

  get isAuthenticated => null;

  Future<void> signOut() async {}
}
