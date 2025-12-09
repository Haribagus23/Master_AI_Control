import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/app_styles.dart';
import 'package:provider/provider.dart';
import '../providers/gesture_provider.dart';

class GestureScreen extends StatefulWidget {
  const GestureScreen({super.key});

  @override
  State<GestureScreen> createState() => _GestureScreenState();
}

class _GestureScreenState extends State<GestureScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _breathingController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Entrance Animation (Fade + Slide)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    ));

    // Start Entrance Animation
    _entranceController.forward();

    // 2. Breathing Animation (Icon Scale)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Standard layout variables

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.black54),
        ),
        title: Text(
          "Gesture Mode",
          style: cBold.copyWith(color: Colors.black87, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),

                    // --- Animated Icon ---
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: cPrimaryBlue.withOpacity(0.1),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: cPrimaryBlue.withOpacity(0.25),
                              blurRadius: 40,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.front_hand_rounded,
                          size: 60,
                          color: cPrimaryBlue,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // --- Titles ---
                    Text(
                      "Hand-Gesture Control",
                      textAlign: TextAlign.center,
                      style: cBold.copyWith(
                        fontSize: 26,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Scroll TikTok/Media with your hand!",
                      textAlign: TextAlign.center,
                      style: cRegular.copyWith(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),

                    const Spacer(flex: 3),

                    // --- Glassmorphism Camera Placeholder ---
                    _buildGlassCameraCard(),

                    const SizedBox(height: 30),

                    // --- Supported Gestures Guide ---
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Supported Gestures",
                        style: cBold.copyWith(
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 110,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildGestureTip(Icons.swipe_up_rounded, "Swipe Up",
                              "Scroll Down"),
                          _buildGestureTip(Icons.swipe_down_rounded,
                              "Swipe Down", "Scroll Up"),
                          _buildGestureTip(Icons.pan_tool_rounded, "Open Hand",
                              "Play/Pause"),
                          _buildGestureTip(
                              Icons.thumb_up_rounded, "Thumb Up", "Like"),
                        ],
                      ),
                    ),

                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGestureTip(IconData icon, String title, String action) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: cPrimaryBlue, size: 30),
          const SizedBox(height: 8),
          Text(
            title,
            style: cBold.copyWith(fontSize: 12, color: cBlack),
            textAlign: TextAlign.center,
          ),
          Text(
            action,
            style: cRegular.copyWith(fontSize: 10, color: cGrey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCameraCard() {
    return Consumer<GestureProvider>(builder: (context, provider, child) {
      bool isCameraActive = provider.state == GestureState.listening ||
          provider.state == GestureState.cameraReady;

      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutExpo,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 40 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: child,
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isCameraActive
                    ? Colors.black
                    : Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withOpacity(0.8),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: isCameraActive
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        // Simulated Feed Background
                        Container(color: Colors.black87),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.videocam_rounded,
                                color: Colors.greenAccent, size: 40),
                            const SizedBox(height: 10),
                            Text(
                              "SIMULATION MODE ACTIVE",
                              style: cBold.copyWith(
                                  color: Colors.greenAccent, fontSize: 16),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "Native Camera Code Missing",
                              style: cRegular.copyWith(
                                  color: Colors.white70, fontSize: 12),
                            ),
                            const SizedBox(height: 20),
                            // Simulated Swipe Prompt
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(20)),
                              child: const Text(
                                  "Try performing a Swipe Up gesture!",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            )
                          ],
                        ),
                        // Stop Button
                        Positioned(
                          bottom: 15,
                          child: TextButton.icon(
                            onPressed: () => provider.stop(),
                            icon: const Icon(Icons.stop_circle_outlined,
                                color: Colors.redAccent),
                            label: const Text("Stop Simulation",
                                style: TextStyle(color: Colors.redAccent)),
                          ),
                        )
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt_rounded,
                            color: cGrey.withOpacity(0.6),
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Camera Feed Placeholder",
                          style: cSemiBold.copyWith(
                            color: cGrey.withOpacity(0.8),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: 140,
                          height: 40,
                          child: OutlinedButton(
                            onPressed: () {
                              context.read<GestureProvider>().initialize();
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: cPrimaryBlue.withOpacity(0.5)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              "Start Camera",
                              style: cSemiBold.copyWith(
                                color: cPrimaryBlue,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
            ),
          ),
        ),
      );
    });
  }
}
