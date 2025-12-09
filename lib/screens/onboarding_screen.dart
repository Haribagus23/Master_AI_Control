import 'package:chatgpt_app_ui/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:chatgpt_app_ui/utils/app_styles.dart';

import '../widgets/onboarding_button.dart';

class OnBoarding extends StatelessWidget {
  const OnBoarding({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
        backgroundColor: cWhite,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.horizontalBlockSize! * 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // 1. Prototype Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cPrimaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: cPrimaryBlue.withOpacity(0.3), width: 1),
                  ),
                  child: Text(
                    "PUBLIC PREVIEW BUILD",
                    style: cBold.copyWith(
                      color: cPrimaryBlue,
                      fontSize: 10,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),

                // 2. Main Content
                Column(
                  children: [
                    SizedBox(height: SizeConfig.verticalBlockSize! * 2),
                    Text("Personal AI Assistant",
                        textAlign: TextAlign.center,
                        style:
                            cBold.copyWith(color: cPrimaryBlue, fontSize: 32)),
                    const SizedBox(height: 15),
                    Text(
                      "Experience the next generation of interaction. Control your AI with voice commands and hand gestures.",
                      style: cRegular.copyWith(
                        color: cGrey,
                        fontSize: 16,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    )
                  ],
                ),

                // 3. Image
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Image.asset('assets/onboarding_image.png'),
                  ),
                ),

                // 4. Action & Disclaimer
                Column(
                  children: [
                    const OnBoardingButton(),
                    SizedBox(height: SizeConfig.verticalBlockSize! * 3),
                    Text(
                      "Prototype v1.0 • Experimental Hand Tracking",
                      style: cRegular.copyWith(
                        color: cGrey.withOpacity(0.5),
                        fontSize: 10,
                      ),
                    ),
                    SizedBox(height: SizeConfig.verticalBlockSize! * 1),
                  ],
                ),
              ],
            ),
          ),
        ));
  }
}
