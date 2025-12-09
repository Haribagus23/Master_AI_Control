import 'package:flutter/material.dart';
import 'package:chatgpt_app_ui/utils/app_styles.dart';

class PlaceholderDetailScreen extends StatelessWidget {
  final String title;

  const PlaceholderDetailScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: cWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: cBlack),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title, style: cBold.copyWith(color: cBlack)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDummyContent(title),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDummyContent(String title) {
    switch (title) {
      case "My Account":
        return Column(
          children: [
            _buildInfoCard("Full Name", "John Doe"),
            _buildInfoCard("Email", "johndoe@example.com"),
            _buildInfoCard("Phone", "+1 234 567 890"),
            _buildInfoCard("Member Since", "December 2024"),
          ],
        );
      case "Favorites":
        return Column(
          children: [
            for (int i = 1; i <= 3; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: cWhite,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          const Icon(Icons.favorite, color: Colors.pinkAccent),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Saved Conversation #$i",
                            style: cBold.copyWith(fontSize: 16)),
                        const SizedBox(height: 5),
                        Text("Dec 0$i, 2024 • AI Assistant",
                            style:
                                cRegular.copyWith(color: cGrey, fontSize: 12)),
                      ],
                    )
                  ],
                ),
              )
          ],
        );
      case "Notifications":
        return Column(children: [
          _buildNotificationItem(
              "New Feature Alert!", "Try out our new Gesture Control", true),
          _buildNotificationItem(
              "System Update", "Bug fixes and performance improvements", false),
          _buildNotificationItem(
              "Subscription", "Your pro trial expires in 3 days", false),
        ]);
      default:
        return Center(
          child: Column(
            children: [
              const SizedBox(height: 50),
              Icon(Icons.construction_rounded,
                  size: 80, color: cGrey.withOpacity(0.3)),
              const SizedBox(height: 20),
              Text(
                "Under Construction",
                style: cBold.copyWith(color: cGrey, fontSize: 20),
              ),
              const SizedBox(height: 10),
              Text(
                "This feature is coming soon in the next update.",
                style: cRegular.copyWith(color: cGrey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
    }
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cWhite,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: cRegular.copyWith(color: cGrey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: cBold.copyWith(color: cBlack, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(String title, String body, bool isNew) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cWhite,
        borderRadius: BorderRadius.circular(15),
        border: isNew ? Border.all(color: cPrimaryBlue.withOpacity(0.3)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: isNew ? Colors.redAccent : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: cBold.copyWith(fontSize: 16)),
                const SizedBox(height: 5),
                Text(body,
                    style: cRegular.copyWith(color: cGrey, fontSize: 13)),
              ],
            ),
          ),
          Text("2m ago", style: cRegular.copyWith(color: cGrey, fontSize: 10)),
        ],
      ),
    );
  }
}
