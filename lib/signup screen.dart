// MedTrace: sign-up screen (patient and doctor), in its own file.
// It reuses the colours and the text style `t()` defined in main.dart.
// Opened from the "Continue" button of the choose-role screen.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';



import 'Login screen.dart';
import 'main.dart'; // t(), cText, cBtnActive, cBtnPressed, cRing1


// ================================================================== SIGN UP
// One screen for both roles: the patient asks for Date of birth, the doctor
// for Specialty. Red borders show validation errors (as in the Figma states).

const cFieldBorder = Color.fromRGBO(7, 40, 41, 0.45);
const cFieldError = Color.fromRGBO(203, 22, 25, 0.55);
const cHint = Color.fromRGBO(0, 0, 0, 0.54);

// Border thickness of the input boxes (Figma uses 0.5, which looks too faint
// on a phone). Raise or lower these two numbers to taste.
const kBorderW = 1.2;
const kBorderErrW = 2.0;

// Vertical positions (bigger number = lower on the screen). The whole
// screen is 874 high, so keep the Continue button's top below 810.
const kLoginTop = 680.0; // "Already have an account? Login"
const kContinueTop = 740.0; // Continue button

// Month / Year dropdown lists: height and height of each row.
const kListH = 150.0;
const kListItemH = 24.0;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.isDoctor});
  final bool isDoctor;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final phone = TextEditingController();
  final spec = TextEditingController();
  bool hidePass = true;
  bool pressed = false;
  final dayCtrl = TextEditingController(); // the day is typed by the user
  int? month, year; // chosen from the dropdown lists
  String? openList; // 'month' | 'year' | null
  bool nameErr = false, emailErr = false, passErr = false;
  bool phoneErr = false, dobErr = false, specErr = false;

  static const months = [
    'Jan', 'Feb', 'Mar', 'April', 'May', 'June',
    'July', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void dispose() {
    for (final c in [name, email, pass, phone, spec, dayCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    setState(() {
      nameErr = name.text.trim().isEmpty;
      emailErr = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.text.trim());
      passErr = pass.text.length < 8;
      phoneErr = phone.text.replaceAll(RegExp(r'\D'), '').length < 10;
      dobErr = !widget.isDoctor && !_dobValid();
      specErr = widget.isDoctor && spec.text.trim().isEmpty;
    });
    final bad = nameErr || emailErr || passErr || phoneErr || dobErr || specErr;
    if (bad) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        body: Center(
          child: Text('Account created for ${name.text.trim()}',
              style: t(20, w: FontWeight.w500, color: cText)),
        ),
      ),
    ));
  }

  bool _dobValid() {
    final d = int.tryParse(dayCtrl.text);
    if (d == null || month == null || year == null) return false;
    final daysInMonth = DateTime(year!, month! + 1, 0).day;
    return d >= 1 && d <= daysInMonth;
  }

  void _toggleList(String id) {
    FocusScope.of(context).unfocus();
    setState(() => openList = openList == id ? null : id);
  }

  List<String> get _items {
    switch (openList) {
      case 'month':
        return months;
      default:
        final now = DateTime.now().year;
        return [for (var y = now; y >= 1920; y--) '$y'];
    }
  }

  void _pick(int index) {
    setState(() {
      switch (openList) {
        case 'month':
          month = index + 1;
          break;
        default:
          year = int.parse(_items[index]);
      }
      openList = null;
      dobErr = false;
    });
  }

  Widget _group(String label, Widget box) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: t(20, w: FontWeight.w500, color: cText)),
      const SizedBox(height: 6),
      box,
    ],
  );

  Widget _input(TextEditingController c, String hint,
      {bool obscure = false,
        TextInputType? keyboard,
        VoidCallback? onChanged}) =>
      Expanded(
        child: TextField(
          controller: c,
          obscureText: obscure,
          keyboardType: keyboard,
          onChanged: (_) => onChanged?.call(),
          cursorColor: cBtnActive,
          style: t(16, color: Colors.black),
          decoration: InputDecoration.collapsed(
              hintText: hint, hintStyle: t(16, color: cHint)),
        ),
      );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark
        .copyWith(statusBarColor: Colors.transparent),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(builder: (context, c) {
        final s = c.maxWidth / 402;
        final totalH = math.max(874 * s, c.maxHeight);
        return SingleChildScrollView(
          child: SizedBox(
            width: c.maxWidth,
            height: totalH,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: 402,
                height: totalH / s,
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  const Positioned(
                      left: 0, top: 0, width: 402, height: 163,
                      child: CustomPaint(painter: SignUpWavePainter())),
                  Positioned(
                    left: 16,
                    top: 78,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const SizedBox(
                          width: 24, height: 24,
                          child: CustomPaint(painter: ChevronPainter())),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 78,
                    child: Center(
                        child: Text('Sign up',
                            style: t(20, w: FontWeight.w500))),
                  ),
                  if (openList != null)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => setState(() => openList = null),
                      ),
                    ),
                  Positioned(
                    left: 16,
                    top: 179,
                    width: 370,
                    child: Column(children: [
                      _group('Full Name',
                          FormBox(error: nameErr, child: Row(children: [
                            _input(name, 'Patient’s name',
                                onChanged: () => setState(() => nameErr = false)),
                          ]))),
                      const SizedBox(height: 12),
                      _group('Email Address',
                          FormBox(error: emailErr, child: Row(children: [
                            _input(email, 'Example.gmail.com',
                                keyboard: TextInputType.emailAddress,
                                onChanged: () => setState(() => emailErr = false)),
                          ]))),
                      const SizedBox(height: 12),
                      _group('Password',
                          FormBox(error: passErr, child: Row(children: [
                            _input(pass, '********',
                                obscure: hidePass,
                                onChanged: () => setState(() => passErr = false)),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => hidePass = !hidePass),
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CustomPaint(
                                    painter: EyePainter(off: hidePass)),
                              ),
                            ),
                          ]))),
                      const SizedBox(height: 12),
                      _group('Phone number',
                          FormBox(error: phoneErr, child: Row(children: [
                            _input(phone, '+20',
                                keyboard: TextInputType.phone,
                                onChanged: () => setState(() => phoneErr = false)),
                            const EgyptFlag(),
                          ]))),
                      const SizedBox(height: 12),
                      if (widget.isDoctor)
                        _group('Specialty',
                            FormBox(error: specErr, child: Row(children: [
                              _input(spec, 'Ex: diabetes and blood pressure',
                                  onChanged: () => setState(() => specErr = false)),
                            ])))
                      else
                        _group(
                          'Date of birth',
                          Row(children: [
                            _dayField(),
                            const SizedBox(width: 12),
                            _dobBox('month', 121,
                                month == null ? 'Month' : months[month! - 1], month != null),
                            const SizedBox(width: 12),
                            _dobBox('year', 115, year == null ? 'Year' : '$year', year != null),
                          ]),
                        ),
                    ]),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: kLoginTop,
                    child: Center(
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                                builder: (_) => LoginScreen(isDoctor: widget.isDoctor))),
                        child: Text.rich(TextSpan(children: [
                          TextSpan(
                              text: 'Already have an account? ',
                              style: t(20, color: const Color.fromRGBO(0, 0, 0, 0.25))),
                          TextSpan(
                              text: 'Login',
                              style: t(20, w: FontWeight.w500, color: cRing1)),
                        ])),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: kContinueTop,
                    width: 370,
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => pressed = true),
                      onTapUp: (_) => setState(() => pressed = false),
                      onTapCancel: () => setState(() => pressed = false),
                      onTap: _submit,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: pressed ? cBtnPressed : cBtnActive,
                          borderRadius: BorderRadius.circular(56),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Continue', style: t(20, color: Colors.white)),
                            const SizedBox(width: 12),
                            const Icon(Icons.arrow_forward,
                                color: Colors.white, size: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (openList != null) ...[
                    Positioned(
                      left: openList == 'month' ? 138 : 271,
                      top: 643, // 6 below the box, as in Figma
                      width: openList == 'month' ? 121 : 115,
                      height: kListH,
                      child: DateDropList(
                        key: ValueKey(openList),
                        items: _items,
                        onPick: _pick,
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        );
      }),
    ),
  );

  BoxDecoration _dobDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: dobErr
        ? Border.all(color: cFieldError, width: kBorderErrW)
        : Border.all(color: cFieldBorder, width: kBorderW),
    boxShadow: dobErr
        ? null
        : const [
      BoxShadow(color: Color.fromRGBO(7, 40, 41, 0.45), blurRadius: 4),
    ],
  );

  /// Day: the user types the number (1 - 31).
  Widget _dayField() => Container(
    width: 110,
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    alignment: Alignment.centerLeft,
    decoration: _dobDecoration(),
    child: TextField(
      controller: dayCtrl,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2),
      ],
      onTap: () => setState(() => openList = null),
      onChanged: (_) => setState(() {
        dobErr = false;
        openList = null;
      }),
      cursorColor: cBtnActive,
      style: t(16, color: Colors.black),
      decoration: InputDecoration.collapsed(
          hintText: 'Day', hintStyle: t(16, color: cHint)),
    ),
  );

  /// Month / Year box: tap it to open its list.
  Widget _dobBox(String id, double w, String text, bool chosen) =>
      GestureDetector(
        onTap: () => _toggleList(id),
        child: Container(
          width: w,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerLeft,
          decoration: _dobDecoration(),
          child: Text(text,
              style: t(16, color: chosen ? Colors.black : cHint)),
        ),
      );
}

/// Scrollable list under the Month / Year box: mouse wheel, touch or mouse
/// drag all work, and a scroll bar shows that there is more to see.
class DateDropList extends StatefulWidget {
  const DateDropList({super.key, required this.items, required this.onPick});
  final List<String> items;
  final void Function(int index) onPick;

  @override
  State<DateDropList> createState() => _DateDropListState();
}

class _DateDropListState extends State<DateDropList> {
  final _ctrl = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Color.fromRGBO(7, 40, 41, 0.45), blurRadius: 6),
      ],
    ),
    clipBehavior: Clip.antiAlias,
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        dragDevices: {
          ui.PointerDeviceKind.touch,
          ui.PointerDeviceKind.mouse,
          ui.PointerDeviceKind.trackpad,
        },
      ),
      child: Scrollbar(
        controller: _ctrl,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _ctrl,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          itemCount: widget.items.length,
          itemExtent: kListItemH,
          itemBuilder: (_, i) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => widget.onPick(i),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(widget.items[i], style: t(16, color: cHint)),
            ),
          ),
        ),
      ),
    ),
  );
}

/// White rounded input box (52 high, radius 16) used by every field.
class FormBox extends StatelessWidget {
  const FormBox({super.key, required this.child, this.error = false, this.width});
  final Widget child;
  final bool error;
  final double? width;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: error ? cFieldError : cFieldBorder,
        width: error ? kBorderErrW : kBorderW,
      ),
    ),
    child: child,
  );
}

/// Egyptian flag from the Figma file (95 x 64 px image, shown at 31.7 x 21.4).
/// It is embedded below as text, so it needs no entry in pubspec.yaml.
class EgyptFlag extends StatelessWidget {
  const EgyptFlag({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 31.7,
    height: 21.4,
    child: Image.memory(
      _flagBytes,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.high,
    ),
  );
}

final Uint8List _flagBytes = base64Decode(_flagB64);
const String _flagB64 =
    'iVBORw0KGgoAAAANSUhEUgAAAF8AAABACAYAAAB8zKu7AAAEnElEQVR42u3by29UVRzA8e85986r82qdTttpKxQCKo/UgolgEzA+Fia40bUxBBYaFv4BujJudGc0MRrcGcNKExZiMKUSiRoe4qMEpIXIs2NpS4fpPO7MfRwX0xJWbFqaueb3XcwkM5uZz5z7OueO+u3cWWPlsnhIa5VlWQQzd7ErUYvBA+9SmbwMSovMo84YkoN93D78IbZWCq9Ww1uogSX4a4HvZmtopbABUAq0aj1La5YMdcEXfEnwBV8SfMGXBF/wJcEXfEnwBV8SfMGXBF/wpYdkoxRe4OBRDddvsbzebIJwiSuDbxxQCrtZnGHr6bHQjRqPMk13jo7IRgwQtgXQ8bEf0EpboYOvzV/i1McbuTb2PnemviWMK89KW0sL6KHK0JHbwt5DV9F2kkblFsZ4KBW+r9L+O3ljwBicxeuAuf+yU5nm9oXD1EpXAKv1njE45RtgDMaYEBxw2377VFRmJ0h2b+Ne8TR2rJNooptmdYZk11aUUjSr0/huBdcpkel9hsrcBKn8sIz81ej8Ny8zcfR1soXdJLJDNGuzRDryaCtCPLsB15knnhkiW9jFxeP7OXtkj+x2VqtINAMa/h57i+r8JbxGidLNk+hIgtmrR/GcErXSJJeOHwRjiCVzgr9aBYGPZSeJpx5ncvwdfvpsFLc2Szq/A21FOfnp81w89iax7Lr7XysM+/zQXFUpbeMHTaLJHjJ9hdbtjUsXWal8F9FkPwQBgd9EKQ3GE/yVn+z4KG3he3UUoK0Y0WSOwHVaW4XfJJLowI6mCLwaSlkEgYsJBH/l+IEHgQ+mBe05ZVK5zRjjt/A9h+zACI1qEb9ZRWkLBQSBK/irgb88+gO/geeW2TD6AfHs+tbBON7Fpj0foXUU36u39vXKIvAcwV8xvt9AKQuW8AFiqQFSuWFOffEEiewGYql+lB1DAb5XQ1sRAq8u+CvN9xyUtlFAfWGK/ObXKBd/BaWZ/2cKr1llsXia3NAr1BdvoJXGmADfrQr+ik8zvTrKirFwY5xt+74mW9hFsns7N3//hL6ntlKc+JJ45ybSvTvZ/uoRKnMTKJTgr0Ze8x6VO0VGD17Bd0q49btEE4/huxXSPSO4zgKJzBCBW8FzSjx3YIpGtYpbn23/0+fxE2PmhRdfatsPWCtdJp5aT/HiV0QTOQyGxuI0OhIj0/cs1dkL1MvXSOeHcZ27BL7DwPDbVOb+ItXdvvM7P46faP+R39H5JLXSFfq376d0+2fSPTuIJnsobHmDdH6EdN9Ohna9R6JrM9qKU9i2n8XZP9oafrlQTIInc1u4N/0LgyOHaNZmAMOtPz/HKV+nc3AvizPn8Rol4ul1lItnyPaPQgjWt+wgaP81UKUsOgdaM5WJzo1kC7sfwF2ew1GEaTHR933s/v4CTw8PMzk1FY45HrWE/KCzaT2EYTINoLe3l++PfYcdBKAtjeM4SGuTpVuzrnLfjpznC74k+IIvCb7gS4Iv+JLgC74k+IIvCb7gS4Iv+NJD8RWhWX77P6UA2wQBmUyG7lwObVmisgalM2kCY1Dnzp4x+XyeB//pJz3aLEtT/PcO/wHd78nKG6UK8wAAAABJRU5ErkJggg==';

/// "<" back arrow (24 x 24).
class ChevronPainter extends CustomPainter {
  const ChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(15, 18)
      ..lineTo(9, 12)
      ..lineTo(15, 6);
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant ChevronPainter old) => false;
}

/// Eye / eye-off icon (24 x 24), paths copied from the Figma file.
class EyePainter extends CustomPainter {
  const EyePainter({required this.off});
  final bool off;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromRGBO(0, 0, 0, 0.54)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate(1, 4);
    canvas.drawPath(off ? _eyeOffPath() : _eyePath(), paint);
    canvas.restore();
    if (off) {
      canvas.drawLine(const Offset(1, 1), const Offset(23, 23), paint);
    } else {
      canvas.drawCircle(const Offset(12, 12), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant EyePainter old) => old.off != off;
}

Path _eyePath() => Path()
  ..moveTo(0, 8)
  ..cubicTo(0, 8, 4, 0, 11, 0)
  ..cubicTo(18, 0, 22, 8, 22, 8)
  ..cubicTo(22, 8, 18, 16, 11, 16)
  ..cubicTo(4, 16, 0, 8, 0, 8)
  ..close();

Path _eyeOffPath() => Path()
  ..moveTo(16.94, 13.94)
  ..cubicTo(15.231, 15.243, 13.149, 15.965, 11, 16)
  ..cubicTo(4, 16, 0, 8, 0, 8)
  ..cubicTo(1.244, 5.682, 2.969, 3.657, 5.06, 2.06)
  ..moveTo(8.9, 0.24)
  ..cubicTo(9.588, 0.079, 10.293, -0.002, 11, 0)
  ..cubicTo(18, 0, 22, 8, 22, 8)
  ..cubicTo(21.393, 9.136, 20.669, 10.205, 19.84, 11.19)
  ..moveTo(13.12, 10.12)
  ..cubicTo(12.845, 10.415, 12.514, 10.651, 12.146, 10.815)
  ..cubicTo(11.778, 10.979, 11.381, 11.067, 10.978, 11.074)
  ..cubicTo(10.575, 11.081, 10.175, 11.007, 9.802, 10.857)
  ..cubicTo(9.428, 10.706, 9.089, 10.481, 8.804, 10.196)
  ..cubicTo(8.519, 9.911, 8.294, 9.572, 8.144, 9.198)
  ..cubicTo(7.993, 8.825, 7.919, 8.425, 7.926, 8.022)
  ..cubicTo(7.933, 7.619, 8.021, 7.222, 8.185, 6.854)
  ..cubicTo(8.349, 6.486, 8.585, 6.155, 8.88, 5.88);

/// Pale wave at the top of the sign-up screens (Group 12, 402 x 163).
class SignUpWavePainter extends CustomPainter {
  const SignUpWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final big = Path()
      ..moveTo(0, 138.859)
      ..cubicTo(23.5, 143.907, 62.707, 151.248, 137, 145.145)
      ..cubicTo(217, 138.574, 242.293, 137.127, 304.5, 157.27)
      ..cubicTo(334.5, 166.984, 397, 160.889, 402, 157.27)
      ..lineTo(402, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(big, Paint()..color = const Color(0xFFD5E7E8));

    canvas.save();
    canvas.translate(295.5, 81.09);
    final lobe = Path()
      ..moveTo(106.5, 0)
      ..cubicTo(94.333, 2.4305, 71.7, 19.5657, 54.5, 44.357)
      ..cubicTo(37.3, 69.148, 8.167, 69.493, 0, 73.341)
      ..cubicTo(26, 84.187, 77, 84.187, 106.5, 76.44)
      ..lineTo(106.5, 0)
      ..close();
    canvas.drawPath(
      lobe,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(85.5, 3.34),
          const Offset(54.5, 103.46),
          const [Color(0xFFB7D8D9), Color(0xFFD5E7E8)],
          const [0.08409, 1.0],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SignUpWavePainter old) => false;
}
