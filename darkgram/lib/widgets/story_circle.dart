import 'package:flutter/material.dart';

class StoryCircle extends StatelessWidget {
  final String username;
  final bool isLive;
  final String? profilePic;
  final VoidCallback? onTap;

  const StoryCircle({
    super.key,
    required this.username,
    this.isLive = false,
    this.profilePic,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: isLive
                      ? [Colors.purple, Colors.red, Colors.orange]
                      : [Colors.grey, Colors.grey],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 30,
                  backgroundImage: profilePic != null
                      ? NetworkImage(profilePic!)
                      : null,
                  child: profilePic == null
                      ? const Icon(Icons.person, size: 30)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 5),
            SizedBox(
              width: 70,
              child: Text(
                username,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
