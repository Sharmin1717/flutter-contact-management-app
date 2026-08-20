import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/contact.dart';

class ContactFormScreen extends StatefulWidget {
  final Contact? contact;

  const ContactFormScreen({super.key, this.contact});

  bool get isEditing => contact != null;

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.contact?.name ?? '');

    phoneController = TextEditingController(text: widget.contact?.phone ?? '');

    emailController = TextEditingController(text: widget.contact?.email ?? '');

    addressController = TextEditingController(
      text: widget.contact?.address ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> saveContact() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.isEditing) {
      final updatedContact = Contact(
        id: widget.contact!.id,
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
        address: addressController.text.trim(),
        isFavorite: widget.contact!.isFavorite,
      );

      await dbHelper.updateContact(updatedContact);
    } else {
      final newContact = Contact(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
        address: addressController.text.trim(),
      );

      await dbHelper.insertContact(newContact);
    }

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Contact' : 'Add Contact'),
        actions: [
          IconButton(onPressed: saveContact, icon: const Icon(Icons.check)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                child: Icon(
                  widget.isEditing ? Icons.edit : Icons.camera_alt,
                  size: 32,
                ),
              ),

              const SizedBox(height: 30),

              _buildTextField(
                controller: nameController,
                label: 'Name',
                hint: 'Enter full name',
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: phoneController,
                label: 'Phone Number',
                hint: 'Enter phone number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: emailController,
                label: 'Email',
                hint: 'Enter email address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: addressController,
                label: 'Address',
                hint: 'Enter address',
                icon: Icons.location_on_outlined,
                maxLines: 3,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: saveContact,
                  child: Text(
                    widget.isEditing ? 'Update Contact' : 'Save Contact',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }

        if (label == 'Email') {
          final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

          if (!emailRegex.hasMatch(value.trim())) {
            return 'Enter a valid email';
          }
        }

        return null;
      },
    );
  }
}
