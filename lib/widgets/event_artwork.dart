import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/event.dart';

class EventArtwork extends StatelessWidget {
  const EventArtwork({
    required this.event,
    super.key,
    this.height = 150,
    this.borderRadius = 20,
  });

  final Event event;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: event.colors,
        ),
      ),
      child: Stack(
        children: [
          if (event.imageAsset case final imageAsset?)
            Positioned.fill(
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _placeholder(),
              ),
            )
          else
            _placeholder(),
          Positioned(
            left: 18,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                context.categoryLabel(event.category),
                style: const TextStyle(
                  color: Color(0xFF373953),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Stack(
      children: [
        Positioned(
          top: -25,
          right: -15,
          child: Icon(
            event.icon,
            size: height * 1.15,
            color: Colors.white.withValues(alpha: 0.28),
          ),
        ),
      ],
    );
  }
}
