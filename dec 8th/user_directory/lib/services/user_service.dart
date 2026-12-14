import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../utils/constants.dart';

class UserPage {
  final List<User> users;
  final int total;

  const UserPage({
    required this.users,
    required this.total,
  });
}

class UserService {
  Future<UserPage> fetchUsers({
    int limit = AppConstants.pageSize,
    int skip = 0,
    String query = '',
  }) async {
    final path = query.isEmpty ? '/users' : '/users/search';

    final uri = Uri.parse('${AppConstants.baseUrl}$path').replace(
      queryParameters: {
        'limit': '$limit',
        'skip': '$skip',
        if (query.isNotEmpty) 'q': query,
      },
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch users: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return UserPage(
      users: (data['users'] as List)
          .map((item) => User.fromJson(item))
          .toList(),
      total: data['total'] as int,
    );
  }
}
