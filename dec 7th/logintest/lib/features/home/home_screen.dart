
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/presentation/auth_notifier.dart';
import '../auth/data/profile_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> incrementCounter(String uid) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({
      'count': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<void> resetCounter(String uid) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({
      'count': 0,
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);

    return authState.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(child: Text('Error: $error')),
      ),
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Not logged in')),
          );
        }

        final profile = ref.watch(profileProvider(user.uid));

        final counterDocument = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid);

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Account'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await ref
                      .read(authNotifierProvider.notifier)
                      .signOut();
                },
              ),
            ],
          ),

          body: Column(
            children: [
              const SizedBox(height: 30),

              profile.when(
                loading: () => const CircularProgressIndicator(),
                error: (error, stack) =>
                    const Text('Could not load profile'),
                data: (data) {
                  final username =
                      data?['username'] ?? 'User';

                  final email =
                      data?['email'] ?? '';

                  final photoUrl =
                      data?['photoUrl'] as String?;

                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundImage:
                            photoUrl != null && photoUrl.isNotEmpty
                                ? NetworkImage(photoUrl)
                                : null,
                        child: photoUrl == null ||
                                photoUrl.isEmpty
                            ? const Icon(
                                Icons.person,
                                size: 45,
                              )
                            : null,
                      ),

                      const SizedBox(height: 12),

                      Text(
                        username,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'UID: ${user.uid}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const Divider(height: 40),

              const Text(
                'My Counter',
                style: TextStyle(fontSize: 20),
              ),

              Expanded(
                child: StreamBuilder<
                    DocumentSnapshot<Map<String, dynamic>>>(
                  stream: counterDocument.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Failed to load counter'),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final data = snapshot.data!.data();

                    final count =
                        (data?['count'] as num?)?.toInt() ?? 0;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        ElevatedButton.icon(
                          onPressed: () =>
                              incrementCounter(user.uid),
                          icon: const Icon(Icons.add),
                          label: const Text('Increment'),
                        ),

                        OutlinedButton.icon(
                          onPressed: () =>
                              resetCounter(user.uid),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
