import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scratcher_ce/scratcher.dart';

class _BrokenImage extends ImageProvider<_BrokenImage> {
  @override
  Future<_BrokenImage> obtainKey(ImageConfiguration configuration) async =>
      this;

  @override
  ImageStreamCompleter loadImage(
    _BrokenImage key,
    ImageDecoderCallback decode,
  ) =>
      OneFrameImageStreamCompleter(Future<ImageInfo>.error(StateError('bad')));
}

Widget _app(Widget child) => MaterialApp(
      home: Center(child: SizedBox(width: 200, height: 200, child: child)),
    );

void main() {
  testWidgets('reset with a duration does not crash after dispose',
      (tester) async {
    final key = GlobalKey<ScratcherState>();
    await tester
        .pumpWidget(_app(Scratcher(key: key, child: const Text('prize'))));
    await tester.pump();
    key.currentState!.reset(duration: const Duration(milliseconds: 300));
    await tester.pumpWidget(_app(const SizedBox()));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cover is still shown when the image fails to load',
      (tester) async {
    await tester.pumpWidget(
      _app(
        Scratcher(
          image: Image(image: _BrokenImage()),
          color: Colors.grey,
          child: const Text('prize'),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    tester.takeException();
    expect(find.text('prize'), findsOneWidget);
    expect(find.byType(GestureDetector), findsOneWidget);
  });

  testWidgets('scratching everything reports 100 and reveals the child',
      (tester) async {
    double last = 0;
    await tester.pumpWidget(
      _app(
        Scratcher(
          brushSize: 60,
          accuracy: ScratchAccuracy.low,
          onChange: (v) => last = v,
          child: const Text('prize'),
        ),
      ),
    );
    await tester.pump();
    final topLeft = tester.getTopLeft(find.byType(Scratcher));
    final gesture = await tester.startGesture(topLeft + const Offset(1, 1));
    for (var y = 0.0; y <= 200; y += 20) {
      for (var x = 0.0; x < 200; x += 10) {
        await gesture.moveTo(topLeft + Offset(x, y));
      }
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(last, 100);
  });
}
