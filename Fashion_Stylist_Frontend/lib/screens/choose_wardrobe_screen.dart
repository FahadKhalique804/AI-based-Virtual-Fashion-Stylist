import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api.dart';

class ChooseWardrobeScreen extends StatefulWidget {
  const ChooseWardrobeScreen({super.key});

  @override
  State<ChooseWardrobeScreen> createState() => _ChooseWardrobeScreenState();
}

class _ChooseWardrobeScreenState extends State<ChooseWardrobeScreen> {
  List<dynamic> _wardrobes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchWardrobes();
  }

  Future<void> _fetchWardrobes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final user = args?['user'] as Map<String, dynamic>?;
    final userId = user?['U_id']?.toString();

    if (userId == null) {
      setState(() {
        _errorMessage = 'User information is missing';
        _isLoading = false;
      });
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(Api.getWardrobes(userId)),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _wardrobes = (data is List) ? data : [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load wardrobes';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error. Please check your connection.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final user = args?['user'] as Map<String, dynamic>?;
    final userId = user?['U_id']?.toString() ?? '—';

    return Scaffold(
      backgroundColor: const Color(0xFFF7E6E6),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User ID header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'User ID: $userId',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D0000),
                ),
              ),
            ),

            // Main content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Wardrobes',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D0000),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_errorMessage != null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red, fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else if (_wardrobes.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: Text(
                            'Please create a wardrobe',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: _wardrobes.length,
                          itemBuilder: (context, index) {
                            final wardrobe = _wardrobes[index];
                            final name = wardrobe['wardrobe_name']?.toString() ?? 'Unnamed';
                            final id = wardrobe['wardrobe_id']?.toString();

                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(vertical: 4),
                              leading: const Icon(Icons.checkroom, color: Colors.black54),
                              title: Text(
                                '• $name',
                                style: const TextStyle(fontSize: 17, color: Colors.black87),
                              ),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/wardrobe-collection',
                                  arguments: {
                                    'wardrobe_id': id,
                                    'wardrobe_name': name,
                                    'user': user,
                                    'wardrobe': wardrobe, // pass whole object if needed later
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Floating action button style create button at bottom
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/create-wardrobe',
                arguments: {
                  'u_id': userId,
                  'user': user,
                  'refresh': _fetchWardrobes, // callback to refresh list after creation
                },
              );
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Create Wardrobe',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E1D1D),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
              elevation: 2,
            ),
          ),
        ),
      ),
    );
  }
}