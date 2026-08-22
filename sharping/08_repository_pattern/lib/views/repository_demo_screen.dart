import 'dart:async';
import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../repositories/post_repository.dart';

class RepositoryDemoScreen extends StatefulWidget {

  const RepositoryDemoScreen({super.key, required this.repository});
  final PostRepository repository;

  @override
  State<RepositoryDemoScreen> createState() => _RepositoryDemoScreenState();
}

class _RepositoryDemoScreenState extends State<RepositoryDemoScreen> {
  bool _isLoading = false;
  String? _errorMessage;
  List<PostModel> _posts = [];
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _isOnline = widget.repository.isOnline;
    _fetchPosts();
  }

  Future<void> _fetchPosts({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await widget.repository.getPosts(forceRefresh: forceRefresh);
      setState(() {
        _posts = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _showAddDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final authorController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Post (Repository)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: authorController, decoration: const InputDecoration(labelText: 'Author')),
              TextField(controller: bodyController, decoration: const InputDecoration(labelText: 'Content'), maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty && bodyController.text.isNotEmpty) {
                final navigator = Navigator.of(ctx);
                await widget.repository.createPost(
                  titleController.text,
                  bodyController.text,
                  authorController.text.isEmpty ? 'Anonymous' : authorController.text,
                );
                navigator.pop();
                if (mounted) {
                  unawaited(_fetchPosts());
                }
              }
            },
            child: const Text('Save through Repository'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Repository Pattern Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services),
            tooltip: 'Clear RAM Cache (L1)',
            onPressed: () {
              widget.repository.clearMemoryCache();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('L1 RAM Cache Cleared! Next fetch will read from Disk or API.')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Force Network Refresh',
            onPressed: () => _fetchPosts(forceRefresh: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Network Simulator Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: _isOnline ? Colors.green.shade50 : Colors.orange.shade50,
            child: Row(
              children: [
                Icon(
                  _isOnline ? Icons.wifi : Icons.wifi_off,
                  color: _isOnline ? Colors.green : Colors.deepOrange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isOnline ? 'Network: ONLINE' : 'Network: OFFLINE SIMULATED',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isOnline ? Colors.green.shade900 : Colors.deepOrange.shade900,
                        ),
                      ),
                      Text(
                        _isOnline
                            ? 'Fetches from Cloud API & syncs to Disk/RAM'
                            : 'Repository automatically falls back to Local DB',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isOnline,
                  activeThumbColor: Colors.green,
                  onChanged: (val) {
                    setState(() {
                      _isOnline = val;
                      widget.repository.isOnline = val;
                    });
                    _fetchPosts();
                  },
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 60, color: Colors.deepOrange),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _fetchPosts(forceRefresh: true),
                child: const Text('Try Fetching Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (_posts.isEmpty) {
      return const Center(child: Text('No posts available.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final post = _posts[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        post.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        post.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: post.isFavorite ? Colors.red : null,
                      ),
                      onPressed: () async {
                        await widget.repository.toggleFavorite(post.id);
                        if (mounted) {
                          unawaited(_fetchPosts());
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(post.body, style: TextStyle(color: Colors.grey.shade800)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'By ${post.author}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    Chip(
                      label: Text(
                        post.dataSourceOrigin,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: post.dataSourceOrigin.contains('RAM')
                          ? Colors.amber.shade100
                          : post.dataSourceOrigin.contains('Disk')
                              ? Colors.purple.shade100
                              : Colors.blue.shade100,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

