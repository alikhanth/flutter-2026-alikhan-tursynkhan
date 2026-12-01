import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_model.dart';

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<NewUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final draft = User(
      id: 0,
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      phone: '000-000-0000',
      address: const Address(
        street: '123 Main St',
        suite: 'Apt. 1',
        city: 'Almaty',
        zipcode: '050000',
        geo: Geo(lat: 43.2389, lng: 76.8897),
      ),
      company: (
      name: 'New Venture',
      catchPhrase: 'Building clean Dart clients',
      ),
    );

    try {
      await context.read<UsersModel>().createUser(draft);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      final message = switch (e) {
        NoConnectionException() => 'No connection. Check network and retry.',
        ServerException(:final status) => 'Server error ($status). Try again.',
        BadResponseException(:final detail) =>
        'Invalid response${detail != null ? ': $detail' : ''}',
        NotFoundException() => 'Endpoint not found (404).',
        UnauthorizedException() => 'Unauthorized request (401).',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  String? _validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Username is required';
    if (trimmed.length < 3) return 'Username must be at least 3 characters';
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final creating = context.select<UsersModel, bool>((m) => m.creating);

    return Scaffold(
      appBar: AppBar(title: const Text('New User')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _UserFormField(
              controller: _nameController,
              label: 'Name',
              enabled: !creating,
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            _UserFormField(
              controller: _usernameController,
              label: 'Username',
              enabled: !creating,
              validator: _validateUsername,
            ),
            const SizedBox(height: 16),
            _UserFormField(
              controller: _emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              enabled: !creating,
              onFieldSubmitted: (_) async {
                if (!creating) await _submit();
              },
              validator: _validateEmail,
            ),
            const SizedBox(height: 24),
            _SaveUserButton(creating: creating, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _UserFormField extends StatelessWidget {
  const _UserFormField({
    required this.controller,
    required this.label,
    required this.enabled,
    required this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      enabled: enabled,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
    );
  }
}

class _SaveUserButton extends StatelessWidget {
  const _SaveUserButton({
    required this.creating,
    required this.onPressed,
  });

  final bool creating;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: creating ? null : onPressed,
      child: creating
          ? const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
          : const Text('Save'),
    );
  }
}