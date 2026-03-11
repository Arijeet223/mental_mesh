import 'package:flutter/material.dart';

// TODO: Load support circle from Firestore via FirebaseService
// TODO: Wire POST /support-message endpoint via ApiService

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  // Demo contacts — TODO: replace with real Firestore data
  final List<Map<String, String>> _contacts = [
    {'name': 'Arjun', 'status': 'Available', 'relation': 'Brother'},
    {'name': 'Meera', 'status': 'Busy', 'relation': 'Best Friend'},
    {'name': 'Rohan', 'status': 'Available', 'relation': 'Partner'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
          ),
          
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeroCard(),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8).copyWith(bottom: 120),
                    itemCount: _contacts.length,
                    itemBuilder: (ctx, i) => _buildContactCard(_contacts[i]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const _CustomBottomNav(),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80), // Above nav bar
        child: FloatingActionButton.extended(
          backgroundColor: Theme.of(context).colorScheme.primary,
          icon: const Icon(Icons.person_add, color: Colors.white),
          label: const Text('Add Contact', style: TextStyle(color: Colors.white)),
          onPressed: () {
            final nameController = TextEditingController();
            final relationController = TextEditingController(); // Changed from roleController to relationController
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Add Support Contact'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Dr. Smith'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: relationController, // Using relationController
                      decoration: const InputDecoration(labelText: 'Relation', hintText: 'e.g. Therapist'), // Changed label to Relation
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty && relationController.text.isNotEmpty) {
                        setState(() {
                          _contacts.add({
                            'name': nameController.text,
                            'status': 'Available', // Default status for new contacts
                            'relation': relationController.text,
                          });
                        });
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Add'),
                  ),
                ],
              )
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRect(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor.withAlpha(200),
            border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(6)),
                  child: const Icon(Icons.hub, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 8),
                const Text('MentalMesh', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            centerTitle: true,
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withAlpha(25)),
      ),
      child: Column(
        children: [
          Icon(Icons.group_add, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          const Text('Your Support Circle', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Send a Mood Ripple to let them know when you need a lift.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildContactCard(Map<String, String> contact) {
    final isAvailable = contact['status'] == 'Available';
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(40)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: primary.withAlpha(25),
                child: Text(contact['name']![0], style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 20)),
              ),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isAvailable ? Colors.green : Colors.orange,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              )
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(contact['relation']!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: isAvailable ? () => _showMessageDialog(context, contact['name']!) : null,
            icon: const Icon(Icons.waving_hand, size: 16),
            label: const Text('Ripple'),
            style: FilledButton.styleFrom(
              backgroundColor: primary.withAlpha(20),
              foregroundColor: primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessageDialog(BuildContext context, String contactName) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send a Ripple to $contactName', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Let them know how you're feeling. They'll get a notification.", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Hey $contactName, I could use some support today...',
                filled: true,
                fillColor: Colors.grey.withAlpha(20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  // TODO: ApiService.sendSupportMessage(sender, contactName, ctrl.text)
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ripple sent to $contactName!')));
                },
                child: const Text('Send Ripple', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _CustomBottomNav extends StatelessWidget {
  const _CustomBottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 24, top: 12, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withAlpha(240),
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(icon: Icons.home_outlined, label: 'Home', isSelected: false, route: '/home'),
          _NavItem(icon: Icons.menu_book, label: 'Journal', isSelected: false, route: '/journal'),
          _NavItem(icon: Icons.hub_outlined, label: 'Mesh', isSelected: false, route: '/mesh'),
          _NavItem(icon: Icons.insights_outlined, label: 'Insights', isSelected: false, route: '/home'),
          _NavItem(icon: Icons.group, label: 'Circle', isSelected: true, route: '/support'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final String route;

  const _NavItem({required this.icon, required this.label, required this.isSelected, required this.route});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: () {
        if (!isSelected) Navigator.pushReplacementNamed(context, route);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: isSelected ? primary : Colors.grey, size: 24),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? primary : Colors.grey)),
        ],
      ),
    );
  }
}
