import 'package:flutter/material.dart';

import '../models/target.dart';
import 'app_theme.dart';

class TargetCard extends StatefulWidget {
  const TargetCard({
    super.key,
    required this.target,
    required this.onTap,
    this.rated = false,
  });

  final Target target;
  final VoidCallback onTap;

  /// True when this student already rated the target.
  final bool rated;

  @override
  State<TargetCard> createState() => _TargetCardState();
}

class _TargetCardState extends State<TargetCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.target.type == 'Teacher';

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: corner,
            boxShadow: [
              BoxShadow(
                color: Color(_hovered ? 0x2214213D : 0x00000000),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: corner,
              side: BorderSide(color: _hovered ? blue : line),
            ),
            child: InkWell(
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _hovered ? blue : blueTint,
                      ),
                      child: AnimatedRotation(
                        turns: _hovered ? -0.05 : 0,
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          isTeacher ? Icons.school_outlined : Icons.celebration_outlined,
                          color: _hovered ? Colors.white : blue,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.target.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: ink, fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.rated ? '${widget.target.type} - Rated' : widget.target.type,
                            style: TextStyle(
                              color: widget.rated ? success : muted,
                              fontSize: 12,
                              fontWeight: widget.rated ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.rated)
                      const Icon(Icons.check_circle, color: success)
                    else
                      AnimatedSlide(
                        offset: Offset(_hovered ? 0.3 : 0, 0),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        child: Icon(Icons.chevron_right, color: _hovered ? blue : muted),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
