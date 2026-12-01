import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_session.dart';

const _stopRed = Color(0xFFC62828);
const _goGreen = Color(0xFF1B7F4B);

/// Floating robot stop button shown on top of every page.
///
/// Tapping it opens a pop-up to stop (or resume) the cart robot. The robot is
/// not connected yet: [AppSession.onRobotCommand] is where the real
/// Raspberry Pi / backend call goes.
class RobotStopButton extends StatelessWidget {
  const RobotStopButton({super.key, required this.navigatorKey});
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final stopped = session.robotStopped;
    return PositionedDirectional(
      start: 16,
      bottom: 96 + MediaQuery.paddingOf(context).bottom,
      child: FloatingActionButton.extended(
        key: const Key('robot-stop-button'),
        heroTag: 'robot-stop',
        backgroundColor: stopped ? _goGreen : _stopRed,
        foregroundColor: Colors.white,
        onPressed: () => _openPopup(session),
        icon: Icon(
          stopped ? Icons.play_arrow_rounded : Icons.front_hand_rounded,
        ),
        label: LText(stopped ? 'Robot stopped' : 'Stop robot'),
      ),
    );
  }

  void _openPopup(AppSession session) {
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
}
