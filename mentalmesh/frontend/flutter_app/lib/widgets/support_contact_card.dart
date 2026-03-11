import 'package:flutter/material.dart';

// TODO: Add online/offline presence dot indicator
// TODO: Show last message preview

class SupportContactCard extends StatelessWidget {
  final String name;
  final String status;
  final VoidCallback onMessage;

  const SupportContactCard({
    super.key,
    required this.name,
    required this.status,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = status == 'Available';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(child: Text(name[0])),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: isAvailable ? Colors.green : Colors.grey,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
          ],
        ),
        title: Text(name),
        subtitle: Text(status,
            style: TextStyle(color: isAvailable ? Colors.green : Colors.grey)),
        trailing: IconButton.filled(
          icon: const Icon(Icons.message, size: 18),
          onPressed: onMessage,
        ),
      ),
    );
  }
}
