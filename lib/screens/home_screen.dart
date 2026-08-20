import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/contact.dart';
import 'contact_details_screen.dart';
import 'contact_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool favoritesOnly;

  const HomeScreen({super.key, this.favoritesOnly = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper dbHelper = DatabaseHelper();

  final TextEditingController searchController = TextEditingController();

  List<Contact> contacts = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadContacts() async {
    setState(() {
      isLoading = true;
    });

    List<Contact> data;

    if (widget.favoritesOnly) {
      data = await dbHelper.getFavoriteContacts();
    } else if (searchController.text.trim().isNotEmpty) {
      data = await dbHelper.searchContacts(searchController.text.trim());
    } else {
      data = await dbHelper.getContacts();
    }

    if (!mounted) return;

    setState(() {
      contacts = data;
      isLoading = false;
    });
  }

  Future<void> openAddContact() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactFormScreen()),
    );

    if (result == true) {
      loadContacts();
    }
  }

  Future<void> openContactDetails(Contact contact) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContactDetailsScreen(contact: contact)),
    );

    if (result == true) {
      loadContacts();
    }
  }

  void searchContacts(String value) {
    loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
        title: Text(widget.favoritesOnly ? 'Favorites' : 'My Contacts'),
        centerTitle: false,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: Column(
        children: [
          if (!widget.favoritesOnly)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: searchController,
                onChanged: searchContacts,
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchController.clear();
                            loadContacts();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : contacts.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: loadContacts,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: contacts.length,
                      itemBuilder: (context, index) {
                        return _buildContactCard(contacts[index]);
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddContact,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildContactCard(Contact contact) {
    final String initial = contact.name.isNotEmpty
        ? contact.name[0].toUpperCase()
        : '?';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          child: Text(
            initial,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          contact.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(contact.email),
            Text(contact.phone),
          ],
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: Icon(contact.isFavorite ? Icons.star : Icons.star_border),
          onPressed: () async {
            await dbHelper.updateFavorite(contact.id!, !contact.isFavorite);

            loadContacts();
          },
        ),
        onTap: () {
          openContactDetails(contact);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.contacts_outlined,
              size: 90,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),
            const Text(
              'No contacts yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.favoritesOnly
                  ? 'You have no favorite contacts.'
                  : 'Add your first contact by tapping the + button.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 32,
                    child: Icon(Icons.contacts, size: 32),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Contact Manager',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('Manage your contacts easily'),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('My Contacts'),
              selected: !widget.favoritesOnly,
              onTap: () {
                Navigator.pop(context);

                if (widget.favoritesOnly) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                }
              },
            ),

            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Favorites'),
              selected: widget.favoritesOnly,
              onTap: () {
                Navigator.pop(context);

                if (!widget.favoritesOnly) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomeScreen(favoritesOnly: true),
                    ),
                  );
                }
              },
            ),

            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Add Contact'),
              onTap: () async {
                Navigator.pop(context);

                await openAddContact();
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About App'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Contact Manager',
                  applicationVersion: '1.0.0',
                  applicationIcon: const Icon(Icons.contacts),
                  children: const [
                    Text('A Flutter local database CRUD application.'),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
