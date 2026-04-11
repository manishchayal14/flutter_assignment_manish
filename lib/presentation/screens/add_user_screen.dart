import 'package:flutter/material.dart';
import '../../di/injection.dart';
import '../cubits/user_cubit.dart';
import 'movie_list_screen.dart';

/// A simple form to add a user with offline support.
class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  late final UserCubit _cubit;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _cubit = sl<UserCubit>();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _jobCtrl.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final name = _nameCtrl.text.trim();
    final job = _jobCtrl.text.trim();
    final result = await _cubit.addUser(name: name, job: job);
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    if (result == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MovieListScreen(
          userId: result.userId,
          userName: name,
          initialMessage: result.successMessage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add User')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _jobCtrl,
                decoration: const InputDecoration(labelText: 'Job'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create User'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
