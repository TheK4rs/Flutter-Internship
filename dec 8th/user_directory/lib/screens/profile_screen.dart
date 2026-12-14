import 'package:flutter/material.dart';

import '../models/user.dart';
import '../widgets/user_avatar.dart';

class ProfileScreen extends StatelessWidget {
  final User user;

  const ProfileScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(child: UserAvatar(imageUrl: user.image, size: 120)),
          const SizedBox(height: 20),
          Center(
            child: Text(
              user.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Center(child: Text('@${user.username}')),
          const SizedBox(height: 32),
          _info('Email', user.email),
          _info('Phone', user.phone),
          _info('Age', '${user.age}'),
          _info('Company', user.company),
          _info('Job title', user.jobTitle),
          _info('Address', user.address),
          _info('City', user.city),
        ],
      ),
    );
  }

  Widget _info(String title, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(color: Colors.grey),
      ),
      subtitle: Text(value.isEmpty ? 'Not available' : value),
    );
  }
}
