import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/contact.dart';
import 'contact_form_screen.dart';

class ContactDetailsScreen extends StatefulWidget {
  final Contact contact;

  const ContactDetailsScreen({super.key, required this.contact});

  @override
  State<ContactDetailsScreen> createState() => _ContactDetailsScreenState();
}

class _ContactDetailsScreenState extends State<ContactDetailsScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();

  late Contact contact;

  @override
  void initState() {
    super.initState();
    contact = widget.contact;
  }

  Future<void> editContact() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContactFormScreen(contact: contact)),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> deleteContact() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Contact'),
          content: Text('Are you sure you want to delete ${contact.name}?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    await dbHelper.deleteContact(contact.id!);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  Future<void> toggleFavorite() async {
    final newValue = !contact.isFavorite;

    await dbHelper.updateFavorite(contact.id!, newValue);

    setState(() {
      contact = contact.copyWith(isFavorite: newValue);
    });
  }

  @override
  Widget build(BuildContext context) {
    final initial = contact.name.isNotEmpty
        ? contact.name[0].toUpperCase()
        : '?';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(contact.isFavorite ? Icons.star : Icons.star_border),
          ),
          IconButton(onPressed: editContact, icon: const Icon(Icons.edit)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 48,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              contact.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            _buildInfoCard(
              icon: Icons.phone,
              title: 'Phone Number',
              value: contact.phone,
            ),

            _buildInfoCard(
              icon: Icons.email,
              title: 'Email',
              value: contact.email,
            ),

            _buildInfoCard(
              icon: Icons.location_on,
              title: 'Address',
              value: contact.address,
            ),

            _buildInfoCard(
              icon: Icons.badge,
              title: 'Contact ID',
              value: contact.id.toString(),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: deleteContact,
                icon: const Icon(Icons.delete),
                label: const Text('Delete Contact'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(
          title,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(value, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}
