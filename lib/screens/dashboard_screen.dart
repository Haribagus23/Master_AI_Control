import 'package:flutter/material.dart';
import 'package:chatgpt_app_ui/utils/app_styles.dart';
import 'package:chatgpt_app_ui/utils/responsive.dart';
import 'chat_screen.dart';
import 'gesture_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Show Welcome/Prototype Dialog once the build is done
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcomeDialog();
    });
  }

  void _showWelcomeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 10,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cWhite,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cPrimaryBlue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.science_rounded,
                      color: cPrimaryBlue, size: 40),
                ),
                const SizedBox(height: 20),
                Text(
                  "Public Preview Build",
                  style: cBold.copyWith(fontSize: 22, color: cBlack),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  "Welcome to the early access of your new AI Assistant. You are experiencing a prototype version designed to showcase our capabilities in:",
                  style: cRegular.copyWith(fontSize: 14, color: cGrey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                _buildFeatureRow(
                    Icons.auto_awesome, "Advanced AI Conversations"),
                const SizedBox(height: 8),
                _buildFeatureRow(
                    Icons.back_hand_rounded, "Experimental Hand Gestures"),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cPrimaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Start Exploring",
                      style: cBold.copyWith(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "v1.0.0 (Beta Channel)",
                  style: cRegular.copyWith(
                      fontSize: 10, color: cGrey.withOpacity(0.6)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: cPrimaryBlue),
        const SizedBox(width: 10),
        Text(text, style: cSemiBold.copyWith(fontSize: 14, color: cBlack)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    // List of screens to switch between
    final List<Widget> screens = [
      _buildHomeView(),
      const Center(child: Text("Explore (Coming Soon)")), // Placeholder
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: Stack(
          children: [
            // --- Main Content Switcher ---
            screens[_selectedIndex],

            // --- Floating Bottom Navigation Bar ---
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: cWhite,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(Icons.grid_view_rounded, 0),
                    _buildNavItem(Icons.explore_rounded, 1),
                    _buildNavItem(Icons.person_rounded, 2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeView() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.horizontalBlockSize! * 6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: SizeConfig.verticalBlockSize! * 4),
          // --- Header Section ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome Back,",
                    style: cRegular.copyWith(color: cGrey, fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Master AI Control",
                    style: cBold.copyWith(color: cBlack, fontSize: 24),
                  ),
                ],
              ),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: cWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                  image: const DecorationImage(
                    image: AssetImage('assets/avatar.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: SizeConfig.verticalBlockSize! * 4),

          // --- Content Section ---
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                _buildModernCard(
                  context,
                  title: "Chat AI",
                  subtitle: "Text & Voice Conversation",
                  icon: Icons.chat_bubble_rounded,
                  gradientColors: [cPrimaryBlue, const Color(0xFF6EACFE)],
                  shadowColor: cPrimaryBlue.withOpacity(0.4),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Chat()),
                    );
                  },
                ),
                SizedBox(height: SizeConfig.verticalBlockSize! * 3),
                _buildModernCard(
                  context,
                  title: "Gesture Control",
                  subtitle: "Scroll Media Hands-Free",
                  icon: Icons.back_hand_rounded,
                  gradientColors: [
                    const Color(0xFF9C27B0),
                    const Color(0xFFE040FB)
                  ],
                  shadowColor: const Color(0xFFE040FB).withOpacity(0.4),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const GestureScreen()),
                    );
                  },
                ),
                SizedBox(height: SizeConfig.verticalBlockSize! * 3),
                // Settings Card (Small)
                _buildModernCard(
                  context,
                  title: "Settings",
                  subtitle: "Configure your AI",
                  icon: Icons.settings_rounded,
                  gradientColors: [
                    const Color(0xFF424242),
                    const Color(0xFF757575)
                  ],
                  shadowColor: Colors.black.withOpacity(0.2),
                  isSmall: true,
                  onTap: () {
                    // Navigate to Profile tab for settings
                    setState(() {
                      _selectedIndex = 2; // Index of Profile
                    });
                  },
                ),
                // Add extra padding at bottom to avoid FAB/Nav overlap
                SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? cPrimaryBlue : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? cWhite : cGrey,
          size: 26,
        ),
      ),
    );
  }

  Widget _buildModernCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required Color shadowColor,
    required VoidCallback onTap,
    bool isSmall = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isSmall ? 100 : 180,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Stack(
          children: [
            // Background Decor (Circles)
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(25),
              child: isSmall
                  ? Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(icon, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 20),
                        Flexible(
                          child: Text(
                            title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(icon, color: Colors.white, size: 32),
                        ),
                        const Spacer(),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Flexible(
                          child: Text(
                            subtitle,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
