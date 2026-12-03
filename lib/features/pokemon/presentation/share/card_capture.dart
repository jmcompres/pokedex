import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

const cardPixelRatio = 3.0;

Future<Uint8List> captureCardPng(
  GlobalKey boundaryKey, {
  double pixelRatio = cardPixelRatio,
}) async {
  final boundary = boundaryKey.currentContext?.findRenderObject();
  if (boundary is! RenderRepaintBoundary) {
    throw StateError('La tarjeta no está en pantalla');
  }

  var needsPaint = false;
  assert(() {
    needsPaint = boundary.debugNeedsPaint;
    return true;
  }());
  if (needsPaint) await WidgetsBinding.instance.endOfFrame;

  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('No se pudo codificar la imagen');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
