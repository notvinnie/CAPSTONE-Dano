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
                    Icon(isTeacher ? Icons.person_outline : Icons.event_outlined,
                        color: blue, size: 28),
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
                          Row(
                            children: [
                              Text(widget.target.type,
                                  style: const TextStyle(color: muted, fontSize: 12)),
                              if (widget.rated) ...[
                                const Text(' \u00b7 ', style: TextStyle(color: muted, fontSize: 12)),
                                const Icon(Icons.check, size: 13, color: blue),
                                const SizedBox(width: 2),
                                const Text(
                                  'Rated',
                                  style: TextStyle(
                                      color: blue, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      widget.rated ? Icons.check_circle : Icons.chevron_right,
                      color: widget.rated ? blue : muted,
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
