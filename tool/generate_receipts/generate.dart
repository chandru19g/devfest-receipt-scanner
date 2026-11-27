// Generates the fictional sample receipts in assets/receipts/.
//
//   dart run tool/generate_receipts/generate.dart
//
// All shop names, addresses and GST numbers are made up.
// Uses only the `image` package (already an app dependency) and its built-in
// bitmap fonts, which are ASCII-only, so amounts are printed as "Rs.".
import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;

const _outDir = 'assets/receipts';
const _paperWidth = 560;

void main() {
  Directory(_outDir).createSync(recursive: true);
  _save('cafe_bill', _photo(_paper(_cafe())));
  _save('supermarket_bill', _photo(_paper(_supermarket())));
  _save('restaurant_bill', _photo(_paper(_restaurant())));
  _save('fuel_receipt', _photo(_paper(_fuel())));
  _save('faded_thermal', _photo(_thermal(_paper(_pharmacy())), angle: 2.5));
  _save('not_a_receipt', _scene());
}

// ---------------------------------------------------------------- receipts

List<_Line> _cafe() => [
  _Line.title('BEAN & BREW CAFE'),
  _Line.center('12, Race Course Road, Coimbatore 641018'),
  _Line.center('GSTIN: 33ABCFB1234K1Z9'),
  _Line.center('Ph: 0422-400 1234'),
  _Line.rule(),
  _Line.pair('Bill No: 4521', 'Date: 05/11/2026'),
  _Line.pair('Table: 7', 'Time: 10:42 AM'),
  _Line.rule(),
  _Line.item('Item', 'Qty', 'Amount'),
  _Line.rule(),
  _Line.item('Filter Coffee', '2', '120.00'),
  _Line.item('Masala Dosa', '1', '110.00'),
  _Line.item('Veg Puff', '2', '70.00'),
  _Line.rule(),
  _Line.pair('Sub Total', '300.00'),
  _Line.pair('CGST @ 2.5%', '7.50'),
  _Line.pair('SGST @ 2.5%', '7.50'),
  _Line.rule(),
  _Line.big('GRAND TOTAL', 'Rs. 315.00'),
  _Line.rule(),
  _Line.center('Paid by UPI'),
  _Line.center('Thank you! Visit again'),
];

List<_Line> _supermarket() {
  const items = [
    ['Ponni Raw Rice 5kg', '1', '345.00'],
    ['Toor Dal 1kg', '1', '168.00'],
    ['Sunflower Oil 1L', '2', '298.00'],
    ['Milk 500ml', '4', '108.00'],
    ['Curd 400g', '1', '45.00'],
    ['Eggs (12)', '1', '84.00'],
    ['Onion 1kg', '2', '76.00'],
    ['Tomato 1kg', '1', '42.00'],
    ['Potato 1kg', '1', '38.00'],
    ['Bananas (dozen)', '1', '60.00'],
    ['Atta 2kg', '1', '112.00'],
    ['Sugar 1kg', '1', '48.00'],
    ['Tea Powder 250g', '1', '135.00'],
    ['Bath Soap (3)', '1', '120.00'],
    ['Dish Wash Gel 500ml', '1', '99.00'],
    ['Biscuits', '3', '90.00'],
  ];
  // Sub total 1,868.00; GST 5% on non-exempt items is shown separately.
  return [
    _Line.title('KOVAI FRESH MART'),
    _Line.center('Avinashi Road, Peelamedu, Coimbatore'),
    _Line.center('GSTIN: 33AAKFK5678M1Z2'),
    _Line.rule(),
    _Line.pair('Invoice: KFM/26/18842', '14-11-2026'),
    _Line.pair('Counter 3', '18:27'),
    _Line.rule(),
    _Line.item('Item', 'Qty', 'Amount'),
    _Line.rule(),
    for (final i in items) _Line.item(i[0], i[1], i[2]),
    _Line.rule(),
    _Line.pair('Items: 16   Qty: 23', ''),
    _Line.pair('Sub Total', '1,868.00'),
    _Line.pair('Discount', '-50.00'),
    _Line.pair('CGST', '14.20'),
    _Line.pair('SGST', '14.20'),
    _Line.rule(),
    _Line.big('NET AMOUNT', 'Rs. 1,846.40'),
    _Line.rule(),
    _Line.pair('Card ****4821', '1,846.40'),
    _Line.center('You saved Rs. 50.00 today!'),
    _Line.center('No exchange without bill'),
  ];
}

List<_Line> _restaurant() => [
  _Line.title('SPICE ROUTE KITCHEN'),
  _Line.center('Multi-cuisine Restaurant'),
  _Line.center('DB Road, RS Puram, Coimbatore 641002'),
  _Line.center('GSTIN: 33AASFS9087Q1Z4'),
  _Line.rule(),
  _Line.pair('Bill: SRK-2291', 'Date: 21/11/2026'),
  _Line.pair('Covers: 4   Steward: Ravi', '8:52 PM'),
  _Line.rule(),
  _Line.item('Paneer Tikka', '1', '320.00'),
  _Line.item('Chettinad Chicken', '1', '380.00'),
  _Line.item('Butter Naan', '4', '240.00'),
  _Line.item('Veg Biryani', '1', '220.00'),
  _Line.item('Fresh Lime Soda', '2', '80.00'),
  _Line.rule(),
  _Line.pair('Sub Total', '1,240.00'),
  _Line.pair('Service Charge @ 5%', '62.00'),
  _Line.pair('CGST @ 2.5%', '32.55'),
  _Line.pair('SGST @ 2.5%', '32.55'),
  _Line.pair('Round Off', '-0.10'),
  _Line.rule(),
  _Line.big('GRAND TOTAL', 'Rs. 1,367.00'),
  _Line.rule(),
  _Line.center('Service charge is optional.'),
  _Line.center('Thank you for dining with us!'),
];

List<_Line> _fuel() => [
  _Line.title('SUNRISE FUELS'),
  _Line.center('Dealer: Sunrise Fuel Station'),
  _Line.center('Trichy Road, Singanallur, Coimbatore'),
  _Line.rule(),
  _Line.pair('Receipt No:', '000731'),
  _Line.pair('Date:', '28/11/2026'),
  _Line.pair('Time:', '07:15:42'),
  _Line.pair('Nozzle No:', '2'),
  _Line.pair('Product:', 'PETROL'),
  _Line.pair('Rate (Rs/L):', '102.85'),
  _Line.pair('Volume (L):', '9.72'),
  _Line.pair('Vehicle No:', 'TN 37 XX 0000'),
  _Line.rule(),
  _Line.big('AMOUNT', 'Rs. 1000.00'),
  _Line.rule(),
  _Line.pair('Mode:', 'CASH'),
  _Line.center('Save fuel, save money'),
  _Line.center('Thank you. Drive safe!'),
];

List<_Line> _pharmacy() => [
  _Line.title('GREEN CROSS PHARMACY'),
  _Line.center('Gandhipuram, Coimbatore 641012'),
  _Line.center('DL No: TN-CBE-20B-00000'),
  _Line.rule(),
  _Line.pair('Bill: GC/7781', '02/11/2026'),
  _Line.rule(),
  _Line.pair('Paracetamol 650 x15', '45.00'),
  _Line.pair('ORS Sachet x4', '88.00'),
  _Line.pair('Vitamin C Tabs x1', '120.00'),
  _Line.pair('Cough Syrup 100ml', '22.50'),
  _Line.rule(),
  _Line.pair('Sub Total', '275.50'),
  _Line.pair('GST @ 4%', '11.00'),
  _Line.big('NET PAYABLE', 'Rs. 286.50'),
  _Line.rule(),
  _Line.center('Get well soon'),
];

// ---------------------------------------------------------------- drawing

enum _Kind { title, center, pair, big, rule }

class _Line {
  _Line.title(this.left) : kind = _Kind.title, right = '', qty = '';
  _Line.center(this.left) : kind = _Kind.center, right = '', qty = '';
  _Line.pair(this.left, this.right) : kind = _Kind.pair, qty = '';
  _Line.item(this.left, this.qty, this.right) : kind = _Kind.pair;
  _Line.big(this.left, this.right) : kind = _Kind.big, qty = '';
  _Line.rule() : kind = _Kind.rule, left = '', right = '', qty = '';

  final _Kind kind;
  final String left;
  final String right;

  /// Optional middle column (quantity), drawn at a fixed position.
  final String qty;
}

final _ink = img.ColorRgb8(35, 35, 40);

int _textWidth(img.BitmapFont font, String text) => text.codeUnits.fold(
  0,
  (w, c) => w + (font.characters[c]?.xAdvance ?? font.base ~/ 2),
);

/// Draws the lines on white receipt paper.
img.Image _paper(List<_Line> lines) {
  const margin = 28;
  final body = img.arial24;
  final title = img.arial48;
  int heightOf(_Line l) => switch (l.kind) {
    _Kind.title => 62,
    _Kind.big => 44,
    _Kind.rule => 18,
    _ => 30,
  };
  final height = 50 + lines.fold<int>(0, (h, l) => h + heightOf(l)) + 40;
  final paper = img.Image(width: _paperWidth, height: height);
  img.fill(paper, color: img.ColorRgb8(252, 251, 247));

  var y = 40;
  for (final line in lines) {
    switch (line.kind) {
      case _Kind.title:
        var font = title;
        if (_textWidth(font, line.left) > _paperWidth - 2 * margin) font = body;
        final x = (_paperWidth - _textWidth(font, line.left)) ~/ 2;
        img.drawString(paper, line.left, font: font, x: x, y: y, color: _ink);
        if (font == body) {
          // Fake bold for long titles.
          img.drawString(
            paper,
            line.left,
            font: font,
            x: x + 1,
            y: y,
            color: _ink,
          );
        }
      case _Kind.center:
        final x = (_paperWidth - _textWidth(body, line.left)) ~/ 2;
        img.drawString(paper, line.left, font: body, x: x, y: y, color: _ink);
      case _Kind.pair || _Kind.big:
        final bold = line.kind == _Kind.big;
        for (final dx in bold ? [0, 1] : [0]) {
          img.drawString(
            paper,
            line.left,
            font: body,
            x: margin + dx,
            y: y,
            color: _ink,
          );
          final rx = _paperWidth - margin - _textWidth(body, line.right);
          img.drawString(
            paper,
            line.right,
            font: body,
            x: rx + dx,
            y: y,
            color: _ink,
          );
          if (line.qty.isNotEmpty) {
            img.drawString(
              paper,
              line.qty,
              font: body,
              x: 330 + dx,
              y: y,
              color: _ink,
            );
          }
        }
      case _Kind.rule:
        for (var x = margin; x < _paperWidth - margin; x += 12) {
          img.drawLine(
            paper,
            x1: x,
            y1: y + 8,
            x2: x + 6,
            y2: y + 8,
            color: _ink,
          );
        }
    }
    y += heightOf(line);
  }
  return paper;
}

/// Faded thermal paper: grey-blue tint, low contrast, speckles, slight blur.
img.Image _thermal(img.Image paper) {
  var out = img.adjustColor(paper, contrast: 0.35, brightness: 1.12);
  out = img.colorOffset(out, red: -6, green: -2, blue: 6);
  out = img.noise(out, 18, type: img.NoiseType.gaussian, random: Random(7));
  out = img.gaussianBlur(out, radius: 1);
  return out;
}

/// Puts the paper on a table background, like a phone photo.
img.Image _photo(img.Image paper, {double angle = 0}) {
  final rotated = angle == 0
      ? paper
      : img.copyRotate(
          paper,
          angle: angle,
          interpolation: img.Interpolation.linear,
        );
  const pad = 50;
  final photo = img.Image(
    width: rotated.width + 2 * pad,
    height: rotated.height + 2 * pad,
  );
  // Warm wooden-table gradient.
  for (final p in photo) {
    final t = p.y / photo.height;
    final grain = (sin(p.y / 7.0) * 4).round();
    p
      ..r = (150 - 30 * t + grain).round()
      ..g = (112 - 25 * t + grain).round()
      ..b = (80 - 20 * t + grain).round();
  }
  // Soft shadow (flat paper only), then the paper.
  if (angle == 0) {
    img.fillRect(
      photo,
      x1: pad + 8,
      y1: pad + 10,
      x2: pad + rotated.width + 8,
      y2: pad + rotated.height + 10,
      color: img.ColorRgba8(0, 0, 0, 60),
    );
  }
  img.compositeImage(
    photo,
    _dropTransparentCorners(rotated),
    dstX: pad,
    dstY: pad,
  );
  return photo;
}

img.Image _dropTransparentCorners(img.Image image) {
  if (image.numChannels == 4) return image;
  final rgba = image.convert(numChannels: 4);
  for (final p in rgba) {
    if (p.r == 0 && p.g == 0 && p.b == 0) p.a = 0;
  }
  return rgba;
}

/// A simple illustrated scene: definitely not a receipt.
img.Image _scene() {
  final scene = img.Image(width: 800, height: 600);
  for (final p in scene) {
    final t = p.y / 600;
    p
      ..r = (120 + 100 * t).round()
      ..g = (180 + 50 * t).round()
      ..b = (240 - 20 * t).round();
  }
  img.fillCircle(
    scene,
    x: 640,
    y: 120,
    radius: 60,
    color: img.ColorRgb8(255, 210, 60),
  );
  // Hills.
  for (var x = 0; x < 800; x++) {
    final h1 = 380 + (sin(x / 90) * 40).round();
    final h2 = 450 + (sin(x / 60 + 2) * 25).round();
    img.drawLine(
      scene,
      x1: x,
      y1: h1,
      x2: x,
      y2: 600,
      color: img.ColorRgb8(90, 160, 80),
    );
    img.drawLine(
      scene,
      x1: x,
      y1: h2,
      x2: x,
      y2: 600,
      color: img.ColorRgb8(60, 130, 60),
    );
  }
  // House.
  img.fillRect(
    scene,
    x1: 200,
    y1: 380,
    x2: 340,
    y2: 480,
    color: img.ColorRgb8(230, 200, 160),
  );
  img.fillPolygon(
    scene,
    vertices: [img.Point(185, 385), img.Point(270, 310), img.Point(355, 385)],
    color: img.ColorRgb8(190, 70, 50),
  );
  img.fillRect(
    scene,
    x1: 255,
    y1: 420,
    x2: 285,
    y2: 480,
    color: img.ColorRgb8(120, 80, 50),
  );
  // Tree.
  img.fillRect(
    scene,
    x1: 480,
    y1: 380,
    x2: 496,
    y2: 470,
    color: img.ColorRgb8(110, 70, 40),
  );
  img.fillCircle(
    scene,
    x: 488,
    y: 360,
    radius: 45,
    color: img.ColorRgb8(40, 120, 50),
  );
  return scene;
}

void _save(String name, img.Image image) {
  final bytes = img.encodeJpg(image, quality: 82);
  File('$_outDir/$name.jpg').writeAsBytesSync(bytes);
  stdout.writeln(
    '$name.jpg  ${image.width}x${image.height}  '
    '${(bytes.length / 1024).toStringAsFixed(0)} KB',
  );
}
