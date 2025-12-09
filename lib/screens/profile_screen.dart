import 'package:flutter/material.dart';
import 'package:chatgpt_app_ui/utils/app_styles.dart';
import 'package:chatgpt_app_ui/utils/responsive.dart';

import 'placeholder_detail_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.horizontalBlockSize! * 6,
        ),
        child: Column(
          children: [
            SizedBox(height: SizeConfig.verticalBlockSize! * 4),
            // --- Profile Header ---
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: cWhite, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: cPrimaryBlue.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                      image: const DecorationImage(
                        image: AssetImage('assets/avatar.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cPrimaryBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: cWhite, width: 2),
                      ),
                      child: const Icon(Icons.edit, color: cWhite, size: 16),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "John Doe",
              style: cBold.copyWith(fontSize: 24, color: cBlack),
            ),
            const SizedBox(height: 5),
            Text(
              "johndoe@example.com",
              style: cRegular.copyWith(fontSize: 14, color: cGrey),
            ),

            const SizedBox(height: 30),

            // --- Premium Banner ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1E2C), Color(0xFF2D2D44)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.workspace_premium,
                        color: Colors.amber, size: 30),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Upgrade to Pro",
                          style: cBold.copyWith(color: cWhite, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Unlock GPT-4 & Voice Cloning",
                          style: cRegular.copyWith(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: cPrimaryBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Upgrade",
                      style: cBold.copyWith(color: cWhite, fontSize: 12),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- Menu Options ---
            _buildProfileOption(
              context,
              icon: Icons.person_outline_rounded,
              title: "My Account",
              color: Colors.blueAccent,
            ),
            _buildProfileOption(
              context,
              icon: Icons.favorite_border_rounded,
              title: "Favorites",
              color: Colors.pinkAccent,
            ),
            _buildProfileOption(
              context,
              icon: Icons.notifications_none_rounded,
              title: "Notifications",
              color: Colors.orangeAccent,
            ),
            _buildProfileOption(
              context,
              icon: Icons.lock_outline_rounded,
              title: "Privacy & Security",
              color: Colors.tealAccent,
            ),
            _buildProfileOption(
              context,
              icon: Icons.help_outline_rounded,
              title: "Help & Support",
              color: Colors.indigoAccent,
            ),

            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => PlaceholderDetailScreen(title: title)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: cWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                title,
                style: cBold.copyWith(fontSize: 16, color: cBlack),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: cGrey, size: 16),
          ],
        ),
      ),
    );
  }
}
