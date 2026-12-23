
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/society_admin_requests_provider.dart';

class RequestSocietyScreen extends ConsumerStatefulWidget {
  const RequestSocietyScreen({super.key});

  @override
  ConsumerState<RequestSocietyScreen> createState() =>
      _RequestSocietyScreenState();
}

class _RequestSocietyScreenState
    extends ConsumerState<RequestSocietyScreen> {
  final _formKey = GlobalKey<FormState>();

  final _societyNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _reasonController = TextEditingController();

  String? _selectedCategory;
  bool _isSubmitting = false;

  final List<String> _categories = [
    'Technology',
    'Sports',
    'Literature',
    'Arts and Culture',
    'Social Welfare',
    'Education',
    'Other',
  ];

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a society category'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Get the user's profile from Firestore.
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        throw Exception('User profile not found.');
      }

      final userData = userDoc.data()!;

      final fullName = userData['fullName']?.toString() ?? '';
      final email = userData['email']?.toString() ?? user.email ?? '';

      if (fullName.isEmpty || email.isEmpty) {
        throw Exception('Your profile name or email is missing.');
      }

      // Submit the society request.
      await ref
          .read(societyAdminRequestsRepositoryProvider)
          .submitRequest(
            fullName: fullName,
            email: email,
            societyName: _societyNameController.text.trim(),
            description: _descriptionController.text.trim(),
            category: _selectedCategory!,
            reason: _reasonController.text.trim(),
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Society request submitted successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      _societyNameController.clear();
      _descriptionController.clear();
      _reasonController.clear();

      setState(() {
        _selectedCategory = null;
      });

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _societyNameController.dispose();
    _descriptionController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request New Society'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              const Icon(
                Icons.groups,
                size: 65,
                color: Colors.deepPurple,
              ),

              const SizedBox(height: 12),

              const Text(
                'Create Your Society',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Submit your society information for Super Admin approval.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 25),

              // Society Name
              TextFormField(
                controller: _societyNameController,
                decoration: const InputDecoration(
                  labelText: 'Society Name',
                  hintText: 'Enter society name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.groups),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter society name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Society Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Society Description',
                  hintText: 'Describe your society and its activities',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter society description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Category
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Society Category',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a category';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Reason
              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Why do you want to create this society?',
                  hintText: 'Explain your purpose and goals',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your reason';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        'Submit Society Request',
                        style: TextStyle(fontSize: 16),
                      ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Your request will remain pending until the Super Admin reviews it.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
