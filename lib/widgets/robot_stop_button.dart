import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_session.dart';

const _stopRed = Color(0xFFC62828);
const _goGreen = Color(0xFF1B7F4B);
const _height = 56.0;
const _width = 136.0;
const _margin = 12.0;

/// Cart-shaped robot stop button ("🛒 STOP") floating on top of every page.
///
/// Tap it to open the stop / resume pop-up. Drag it to move it out of the
/// way. The robot is not connected yet: [AppSession.onRobotCommand] is where
/// the real Raspberry Pi / backend call goes.
class RobotStopButton extends StatefulWidget {
  const RobotStopButton({super.key, required this.navigatorKey});
  final GlobalKey<NavigatorState> navigatorKey;
  @override
  State<RobotStopButton> createState() => _RobotStopButtonState();
}

class _RobotStopButtonState extends State<RobotStopButton> {
  /// Top-left corner chosen by dragging; null means the default corner.
  Offset? _position;

  Offset _defaultPosition(Size screen, EdgeInsets padding, bool rtl) {
    // Bottom corner on the "end" side, just above the bottom navigation bar.
    final x = rtl ? _margin : screen.width - _width - _margin;
    final y = screen.height - _height - 92 - padding.bottom;
    return Offset(x, y);
  }

  Offset _clamp(Offset value, Size screen, EdgeInsets padding) => Offset(
    value.dx.clamp(_margin, screen.width - _width - _margin),
    value.dy.clamp(
      padding.top + _margin,
      screen.height - _height - padding.bottom - _margin,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final stopped = session.robotStopped;
    final screen = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final position = _clamp(
      _position ?? _defaultPosition(screen, padding, rtl),
      screen,
      padding,
    );
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: GestureDetector(
        onPanUpdate: (details) => setState(
          () => _position = _clamp(position + details.delta, screen, padding),
        ),
        child: Semantics(
          button: true,
          label: context.tr(stopped ? 'Robot stopped' : 'Stop robot'),
          child: Material(
            key: const Key('robot-stop-button'),
            color: stopped ? _goGreen : _stopRed,
            shape: const StadiumBorder(
              side: BorderSide(color: Colors.white, width: 3),
            ),
            elevation: 6,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => _openRobotPopup(widget.navigatorKey, session),
              child: SizedBox(
                width: _width,
                height: _height,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  textDirection: TextDirection.ltr,
                  children: [
                    const Icon(
                      Icons.shopping_cart_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 8),
                    // Always the English word, like a road STOP sign.
                    Text(
                      stopped ? 'GO' : 'STOP',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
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

void _openRobotPopup(
  GlobalKey<NavigatorState> navigatorKey,
  AppSession session,
) {
  final context = navigatorKey.currentContext;
  if (context == null) return;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => ListenableBuilder(
      listenable: session,
      builder: (dialogContext, _) {
        final stopped = session.robotStopped;
        return AlertDialog(
          key: const Key('robot-popup'),
          icon: Icon(
            Icons.smart_toy_outlined,
            size: 48,
            color: stopped ? _stopRed : _goGreen,
          ),
          title: const LText('Cart robot', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LText(
                stopped ? 'The robot is stopped.' : 'The robot is moving.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: stopped ? _stopRed : _goGreen,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 64,
                child: FilledButton.icon(
                  key: Key(stopped ? 'robot-resume' : 'robot-stop'),
                  style: FilledButton.styleFrom(
                    backgroundColor: stopped ? _goGreen : _stopRed,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  onPressed: () {
                    session.setRobotStopped(!stopped);
                    Navigator.of(dialogContext).pop();
                  },
                  icon: Icon(
                    stopped
                        ? Icons.play_arrow_rounded
                        : Icons.stop_circle_outlined,
                    size: 30,
                  ),
                  label: LText(stopped ? 'Resume robot' : 'STOP'),
                ),
              ),
              const SizedBox(height: 12),
              const LText(
                'Tip: drag the cart button to move it.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Color(0xFF596170)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const LText('Close'),
            ),
          ],
        );
      },
    ),
  );
}
