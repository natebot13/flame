import 'dart:ui';

import 'package:canvas_test/canvas_test.dart';
import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:flame_test/flame_test.dart';
import 'package:test/test.dart';

void main() {
  group('Trimmed Sprite', () {
    late Image image;

    setUpAll(() async => image = await generateImage(32, 32));

    Rect drawnRect(Sprite sprite, {Vector2? size, Anchor? anchor}) {
      final canvas = _RectCanvas();
      sprite.render(canvas, size: size, anchor: anchor ?? Anchor.topLeft);
      return canvas.dst!;
    }

    // A 16x16 sprite that was trimmed to the 8x4 region at (2, 6).
    Sprite trimmed() => Sprite(
      image,
      srcPosition: Vector2(10, 10),
      srcSize: Vector2(8, 4),
      untrimmedPosition: Vector2(2, 6),
      untrimmedSize: Vector2(16, 16),
    );

    test('is offset to its place in the untrimmed sprite', () {
      expect(drawnRect(trimmed()), const Rect.fromLTWH(2, 6, 8, 4));
    });

    test('is anchored by the untrimmed size', () {
      expect(
        drawnRect(trimmed(), anchor: Anchor.center),
        const Rect.fromLTWH(-6, -2, 8, 4),
      );
    });

    test('scales the trim offset with the render size', () {
      expect(
        drawnRect(trimmed(), size: Vector2(16, 8), anchor: Anchor.center),
        const Rect.fromLTWH(-12, -4, 16, 8),
      );
    });

    test('untrimmed sprites are anchored by the render size', () {
      final sprite = Sprite(image, srcSize: Vector2(8, 4));
      expect(sprite.untrimmedSize, Vector2(8, 4));
      expect(
        drawnRect(sprite, size: Vector2(16, 8), anchor: Anchor.center),
        const Rect.fromLTWH(-8, -4, 16, 8),
      );
    });

    test('keeps the trim info when rasterized', () async {
      final raster = await trimmed().rasterize();
      expect(raster.untrimmedPosition, Vector2(2, 6));
      expect(raster.untrimmedSize, Vector2(16, 16));
    });
  });
}

class _RectCanvas extends MockCanvas {
  Rect? dst;

  @override
  void drawImageRect(Image image, Rect src, Rect dst, Paint paint) {
    this.dst = dst;
  }
}
