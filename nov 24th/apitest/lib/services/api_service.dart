
import 'package:dio/dio.dart';
import '../models/post.dart';

class ApiService {
  // Dio instance thing ig
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // GET all posts
  Future<List<Post>> getPosts() async {
    try {
      final response = await _dio.get('/posts');

      final List<dynamic> data = response.data;

      return data
          .map((json) => Post.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw Exception(
        'Failed to fetch posts: ${e.message}',
      );
    } catch (e) {
      throw Exception(
        'An unexpected error occurred: $e',
      );
    }
  }

  // GET a single post
  Future<Post> getPost(int id) async {
    try {
      final response = await _dio.get('/posts/$id');

      return Post.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        'Failed to fetch post: ${e.message}',
      );
    }
  }

  // CREATE
  Future<Post> createPost(Post post) async {
    try {
      final response = await _dio.post(
        '/posts',
        data: post.toJson(),
      );

      return Post.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        'Failed to create post: ${e.message}',
      );
    }
  }

  // UPDATE
  Future<Post> updatePost(Post post) async {
    try {
      final response = await _dio.put(
        '/posts/${post.id}',
        data: post.toJson(),
      );

      return Post.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(
        'Failed to update post: ${e.message}',
      );
    }
  }

  // DELETE
  Future<void> deletePost(int id) async {
    try {
      await _dio.delete('/posts/$id');
    } on DioException catch (e) {
      throw Exception(
        'Failed to delete post: ${e.message}',
      );
    }
  }
}
