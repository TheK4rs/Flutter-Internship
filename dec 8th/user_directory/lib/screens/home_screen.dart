import 'dart:async';
import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/user_service.dart';
import '../utils/constants.dart';
import '../widgets/user_card.dart';
import '../widgets/loading_indicator.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final UserService _service = UserService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final List<User> _users = [];

  Timer? _debounce;

  bool _isLoading = false;
  bool _hasMore = true;
  String _query = '';
  String? _error;

  int _skip = 0;
  int _total = 0;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadUsers();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      _loadUsers();
    }
  }

  Future<void> _loadUsers() async {
    if (_isLoading || !_hasMore) return;

    final request = _requestId;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final page = await _service.fetchUsers(
        limit: AppConstants.pageSize,
        skip: _skip,
        query: _query,
      );

      if (!mounted || request != _requestId) return;

      setState(() {
        _users.addAll(page.users);
        _skip += page.users.length;
        _total = page.total;
        _hasMore = _skip < _total;
      });
    } catch (e) {
      if (!mounted || request != _requestId) return;

      setState(() {
        _error = 'Unable to load users. Check your connection.';
      });
    } finally {
      if (mounted && request == _requestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _search(String value) {
    _debounce?.cancel();

    _debounce = Timer(AppConstants.searchDebounce, () {
      _requestId++;

      setState(() {
        _query = value.trim();
        _users.clear();
        _skip = 0;
        _total = 0;
        _hasMore = true;
        _isLoading = false;
        _error = null;
      });

      _loadUsers();
    });
  }

  Future<void> _refresh() async {
    _requestId++;

    setState(() {
      _users.clear();
      _skip = 0;
      _total = 0;
      _hasMore = true;
      _isLoading = false;
      _error = null;
    });

    await _loadUsers();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openProfile(User user) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'People',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Search people...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: _buildList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_users.isEmpty && _isLoading) {
      return const Center(child: LoadingIndicator());
    }

    if (_users.isEmpty && _error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 100),
          Center(child: Text(_error!)),
          Center(
            child: TextButton(
              onPressed: _refresh,
              child: const Text('Retry'),
            ),
          ),
        ],
      );
    }

    if (_users.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 100),
          Center(child: Text('No users found')),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _users.length + (_isLoading || _error != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _users.length) {
          if (_error != null) {
            return Center(
              child: TextButton(
                onPressed: _loadUsers,
                child: const Text('Retry loading'),
              ),
            );
          }

          return const LoadingIndicator();
        }

        final user = _users[index];

        return UserCard(
          key: ValueKey(user.id),
          user: user,
          onTap: () => _openProfile(user),
        );
      },
    );
  }
}
