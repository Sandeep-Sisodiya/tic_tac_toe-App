import 'package:flutter/material.dart';

class BoardTile extends StatefulWidget {
  final int index;
  final String value;
  final bool highlight;
  final VoidCallback onTap;
  const BoardTile({
    super.key,
    required this.index,
    required this.value,
    required this.highlight,
    required this.onTap,
  });

  @override
  State<BoardTile> createState() => _BoardTileState();
}

class _BoardTileState extends State<BoardTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  @override
  void didUpdateWidget(covariant BoardTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.value != '') {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: widget.highlight ? Colors.white.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Text(
              widget.value,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: widget.value == 'X' ? Colors.cyanAccent : Colors.pinkAccent,
                shadows: widget.highlight
                    ? [const Shadow(color: Colors.yellow, blurRadius: 10)]
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
