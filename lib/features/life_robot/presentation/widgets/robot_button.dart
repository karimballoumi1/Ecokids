import 'package:flutter/material.dart';
import 'package:avatar_glow/avatar_glow.dart';

/// Central robot button that triggers voice recording
/// Shows different states: idle, listening, thinking
class RobotButton extends StatelessWidget {
  final bool isListening;
  final bool isThinking;
  final VoidCallback onPressed;

  const RobotButton({
    Key? key,
    required this.isListening,
    required this.isThinking,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color buttonColor;
    IconData icon;
    String tooltip;

    if (isThinking) {
      buttonColor = Colors.purple;
      icon = Icons.psychology;
      tooltip = 'Thinking...';
    } else if (isListening) {
      buttonColor = Colors.red;
      icon = Icons.mic;
      tooltip = 'Listening...';
    } else {
      buttonColor = Colors.blue;
      icon = Icons.mic_none;
      tooltip = 'Tap to speak';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AvatarGlow(
          glowColor: buttonColor,
          glowRadiusFactor: isListening || isThinking ? 0.6 : 0.3,
          duration: Duration(milliseconds: isListening ? 1000 : 2000),
          repeat: isListening || isThinking,
          child: Material(
            elevation: 8.0,
            shape: const CircleBorder(),
            color: Colors.transparent,
            child: InkWell(
              onTap: isThinking ? null : onPressed,
              customBorder: const CircleBorder(),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      buttonColor,
                      buttonColor.withOpacity(0.7),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: buttonColor.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: isThinking
                    ? _buildThinkingAnimation()
                    : Icon(
                        icon,
                        size: 50,
                        color: Colors.white,
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          tooltip,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildThinkingAnimation() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const Icon(
            Icons.psychology,
            size: 30,
            color: Colors.white70,
          ),
        ],
      ),
    );
  }
}
