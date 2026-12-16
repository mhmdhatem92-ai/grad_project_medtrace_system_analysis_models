// MedTrace: splash + onboarding + "Create your account" screens.
// Every position, size, color and radius below was read from the Figma file
// (design frame = 402 x 874). The canvas scales to any phone width.
//
// Image folder and file names are set once, near the top (kImagesDir, kBgFile...).
// Without them the screens still run, using simple fallbacks.

import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'signup screen.dart';


void main() => runApp(const MedTraceApp());

// ------------------------------------------------------------------ tokens

const kFont = 'Inter';

/// onboarding_bg.png (Rectangle 4 from Figma) already has the blur and teal
/// tint baked in, so the code must not add them a second time.
/// Set to false if you ever use the raw, unblurred photo instead.
const kBgAlreadyBlurred = true;

// ---- Image locations: change these if your folder or file names differ. ----
// Folder (relative to the project root, as registered in pubspec.yaml):
const kImagesDir = 'images';
const kBgFile = 'Rectangle 4.png'; // hospital background
const kHeartFile = 'Heart.png'; // 3D heart + chart
const kDoctorFile = 'doctor.png';
const kPatientFile = 'patient.png';

const cSplashBg = Color(0xFF1F6B6E);
const cRing1 = Color(0xFF1E7275);
const cRing2 = Color(0xFF1C686B);
const cRing3 = Color(0xFF235F61);
const cRoleBg = Color(0xFFE9F2F2);
const cBrand = Color(0xFF114345);
const cText = Color(0xFF072829);
const cTeal = Color(0xFF16595C);
const cBadge = Color(0xFF0B5154);
const cBtnInactive = Color(0xFF476566);
const cBtnActive = Color(0xFF0B5A5D);
const cBtnPressed = Color(0xFF084143);
const cJourneyPill = Color(0xFF0F4043);
const cYellow = Color(0xFFFFDE22);
const cMarkOutline = Color(0xFF0B4144); // outline of the heartbeat logo

TextStyle t(double size,
    {FontWeight w = FontWeight.w400, Color color = Colors.black}) =>
    TextStyle(fontFamily: kFont, fontSize: size, fontWeight: w, color: color);

class MedTraceApp extends StatelessWidget {
  const MedTraceApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MedTrace',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, fontFamily: kFont),
    home: const SplashScreen(),
  );
}

// ------------------------------------------------------------------ canvas

/// Lays children out in Figma coordinates (402 wide). The height follows the
/// phone's aspect ratio; anchor things to the bottom with `bottom:`.
class DesignCanvas extends StatelessWidget {
  const DesignCanvas({super.key, required this.background, required this.builder});
  final Color background;
  final List<Widget> Function(double h) builder;

  static const double w = 402;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final s = c.maxWidth / w;
    final h = c.maxHeight / s;
    return SizedBox(
      width: c.maxWidth,
      height: c.maxHeight,
      child: ColoredBox(
        color: background,
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(clipBehavior: Clip.hardEdge, children: builder(h)),
          ),
        ),
      ),
    );
  });
}

Widget asset(String name, {required Widget fallback, BoxFit fit = BoxFit.cover}) =>
    Image.asset('$kImagesDir/$name',
        fit: fit,
        filterQuality: FilterQuality.high, // smoother scaling, less pixelation
        isAntiAlias: true,
        errorBuilder: (_, __, ___) => fallback);

// -------------------------------------------------------------- logo mark

/// The heartbeat line (dark outline + white line + yellow dot) from Figma.
class MarkPainter extends CustomPainter {
  MarkPainter(this.pts, this.origin, this.outlineW, this.whiteW, this.dot,
      [this.progress = 1.0]);
  final List<Offset> pts;
  final Offset origin;
  final double outlineW, whiteW;
  final Rect dot;
  final double progress; // 0..1, how much of the line is drawn

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..moveTo(pts.first.dx + origin.dx, pts.first.dy + origin.dy);
    for (final p in pts.skip(1)) {
      full.lineTo(p.dx + origin.dx, p.dy + origin.dy);
    }
    var path = full;
    var dotRect = dot;
    if (progress < 1) {
      // Draw only part of the line; the yellow dot rides on the tip.
      final metric = full.computeMetrics().first;
      final len = metric.length * progress;
      path = metric.extractPath(0, len);
      final tip = metric.getTangentForOffset(len)!.position;
      dotRect = Rect.fromCenter(center: tip, width: dot.width, height: dot.height);
    }
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke(cMarkOutline, outlineW));
    canvas.drawPath(path, stroke(Colors.white, whiteW));
    canvas.drawOval(
      dotRect,
      Paint()
        ..shader = const SweepGradient(
            colors: [Color(0xFFE2E691), Color(0xFFFFDE22)])
            .createShader(dotRect),
    );
  }

  @override
  bool shouldRepaint(covariant MarkPainter old) => old.progress != progress;
}

// Splash logo: 136 x 138 frame.
Widget splashMark([double progress = 1]) => CustomPaint(
  size: const Size(136, 138),
  painter: MarkPainter(
    const [
      Offset(0, 50.50144),
      Offset(22.90332, 50.50144),
      Offset(34.85288, 0),
      Offset(53.27512, 94),
      Offset(74.68475, 9.98134),
      Offset(89.12379, 70.92003),
      Offset(99.08176, 50.50144),
      Offset(114.88148, 50.50144),
    ],
    const Offset(11, 0),
    21,
    5,
    const Rect.fromLTWH(119, 44, 13.057, 13.136),
    progress,
  ),
);

// Onboarding logo: 105 x 107 frame.
Widget roleMark() => CustomPaint(
  size: const Size(105, 107),
  painter: MarkPainter(
    const [
      Offset(0, 39.15691),
      Offset(17.68271, 39.15691),
      Offset(26.90848, 0),
      Offset(41.13153, 72.88406),
      Offset(57.66102, 7.73915),
      Offset(68.80881, 54.98872),
      Offset(76.49695, 39.15691),
      Offset(88.69527, 39.15691),
    ],
    const Offset(8.4926, 12.4058),
    19,
    4,
    const Rect.fromLTWH(93, 47, 9.08, 9.174),
  ),
);

// ---------------------------------------------------------------- splash

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // The heartbeat line draws itself (the 7 frames in the Figma "Group 6").
  late final AnimationController _draw = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500))
    ..forward();
  late final Animation<double> _progress =
  CurvedAnimation(parent: _draw, curve: Curves.easeInOut);

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()));
    });
  }

  // Quarter-ring shapes. Top ones are rotated 180 deg in Figma, so their
  // rounded corner is bottom-left; bottom ones round the top-right corner.
  Widget _top(double l, double top, double w, double h, Color c, double r) =>
      Positioned(
        left: l,
        top: top,
        width: w,
        height: h,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(r))),
        ),
      );

  Widget _bottom(double l, double figmaTop, double w, double h, Color c, double r) =>
      Positioned(
        left: l,
        bottom: 874 - (figmaTop + h),
        width: w,
        height: h,
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.only(topRight: Radius.circular(r))),
        ),
      );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light
        .copyWith(statusBarColor: Colors.transparent),
    child: Scaffold(
      backgroundColor: cSplashBg,
      body: DesignCanvas(
        background: cSplashBg,
        builder: (h) {
          final dy = (h - 874) / 2; // keep the logo vertically centred
          return [
            _top(0, 0, 402, 326, cRing1, 500),
            _top(41, 0.92, 361, 276.551, cRing2, 500),
            _top(84, 0, 315, 228.933, cRing3, 600),
            _bottom(0, 518, 399, 356, cRing1, 500),
            _bottom(0, 571, 357.955, 302, cRing2, 500),
            _bottom(0, 624, 316, 250, cRing3, 600),
            Positioned(
              left: 133,
              top: 362 + dy,
              child: AnimatedBuilder(
                animation: _progress,
                builder: (_, __) => splashMark(_progress.value),
              ),
            ),
            Positioned(
              left: 133,
              top: 466 + dy,
              width: 136,
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'Med', style: t(28, w: FontWeight.w700, color: Colors.white)),
                  TextSpan(text: 'Trace', style: t(28, color: Colors.white)),
                ]),
              ),
            ),
          ];
        },
      ),
    ),
  );
}

// ------------------------------------------------------------- onboarding

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light
        .copyWith(statusBarColor: Colors.transparent),
    child: Scaffold(
      backgroundColor: const Color(0xFF16595C),
      body: DesignCanvas(
        background: const Color(0xFF16595C),
        builder: (h) => [
          // Hospital photo, full bleed.
          Positioned.fill(
            child: asset(kBgFile,
                fallback: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF5E8F90), Color(0xFF2B6C6E)],
                    ),
                  ),
                )),
          ),
          // Blur 6 + teal tint (rgba 30,114,117,0.54).
          if (!kBgAlreadyBlurred)
            Positioned.fill(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(color: const Color.fromRGBO(30, 114, 117, 0.54)),
                ),
              ),
            ),
          // Dark teal fade over the bottom part (Rectangle 5).
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 727,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(11, 81, 84, 0),
                    Color.fromRGBO(11, 81, 84, 0.85),
                    Color.fromRGBO(11, 81, 84, 0.85),
                  ],
                  stops: [0.2982, 0.5763, 1.0],
                ),
              ),
            ),
          ),
          // 3D heart + chart picture.
          Positioned(
            left: 73,
            top: 188,
            width: 255,
            height: 281,
            child: asset(kHeartFile,
                fit: BoxFit.fill,
                fallback: const CustomPaint(painter: HeartPainter())),
          ),
          // Headline + body, bottom-anchored (Figma top 537).
          Positioned(
            left: 29,
            width: 345,
            bottom: 167,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(TextSpan(children: [
                  TextSpan(text: 'Your Health,', style: t(36, w: FontWeight.w500, color: Colors.white)),
                  TextSpan(text: ' ', style: t(28, w: FontWeight.w500, color: Colors.white)),
                ])),
                Text('Intelligently Traced', style: t(36, w: FontWeight.w600, color: cYellow)),
                const SizedBox(height: 24),
                SizedBox(
                  width: 267,
                  child: Text(
                    'Keep track of your medications, appointments, and health journey -All in one place',
                    style: t(16, w: FontWeight.w500, color: const Color.fromRGBO(255, 255, 255, 0.64)),
                  ),
                ),
              ],
            ),
          ),
          // "Start your journey" pill button (left 36, top 742, 331 wide).
          // The round arrow stretches into a pill when pressed/hovered,
          // like in the Figma prototype.
          Positioned(
            left: 36,
            bottom: 72,
            width: 331,
            child: JourneyButton(
              onDone: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RoleScreen())),
            ),
          ),
        ],
      ),
    ),
  );
}

class JourneyButton extends StatefulWidget {
  const JourneyButton({super.key, required this.onDone});
  final Future<dynamic> Function() onDone;

  @override
  State<JourneyButton> createState() => _JourneyButtonState();
}

class _JourneyButtonState extends State<JourneyButton> {
  bool expanded = false;

  Future<void> _go() async {
    setState(() => expanded = true);
    await Future.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    await widget.onDone();
    if (mounted) setState(() => expanded = false);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => expanded = true),
    onExit: (_) => setState(() => expanded = false),
    child: GestureDetector(
      onTapDown: (_) => setState(() => expanded = true),
      onTapCancel: () => setState(() => expanded = false),
      onTap: _go,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(56)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Start your journey',
                style: t(16, w: FontWeight.w500, color: cTeal)),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              width: expanded ? 82 : 36, // circle -> pill
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: expanded ? cJourneyPill : cTeal,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.arrow_forward,
                  color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------- choose a role

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  String? role; // 'Doctor' or 'Patient'
  bool pressed = false;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark
        .copyWith(statusBarColor: Colors.transparent),
    child: Scaffold(
      backgroundColor: cRoleBg,
      body: DesignCanvas(
        background: cRoleBg,
        builder: (h) => [
          const Positioned(
              left: 0, top: 0, width: 402, height: 328,
              child: CustomPaint(painter: WavePainter())),
          // Figma has top: 117, which makes the logo touch the word MedTrace.
          // Moved up 12 to leave a small gap; raise/lower this number to adjust.
          Positioned(left: 146, top: 111, child: roleMark()),
          Positioned(
            left: 142,
            top: 207,
            width: 117,
            child: Text.rich(TextSpan(children: [
              TextSpan(text: 'Med', style: t(24, w: FontWeight.w700, color: cBrand)),
              TextSpan(text: 'Trace', style: t(24, color: cBrand)),
            ])),
          ),
          Positioned(
            left: 99,
            top: 242,
            child: Text('Better insights, Healthier tomorrows',
                style: t(12, color: const Color.fromRGBO(0, 0, 0, 0.57))),
          ),
          Positioned(
            left: 16,
            top: 72,
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: const Icon(Icons.arrow_back, size: 24, color: Colors.black),
            ),
          ),
          Positioned(
              left: 16, top: 328,
              child: Text('Create your account', style: t(24, w: FontWeight.w500))),
          Positioned(
            left: 18,
            top: 363,
            child: Text('First, tell us who you are',
                style: t(16, color: const Color.fromRGBO(0, 0, 0, 0.58))),
          ),
          // Cards + Continue (frame: left 16, top 408, 370 x 366).
          Positioned(
            left: 16,
            top: 408,
            width: 370,
            height: 366,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                top: 0,
                child: RoleCard(
                  label: 'Doctor',
                  description:
                  'Access your patient’s records, insights, and manage\u00A0appointments.',
                  descHeight: 50,
                  image: kDoctorFile,
                  selected: role == 'Doctor',
                  onTap: () => setState(() => role = 'Doctor'),
                ),
              ),
              Positioned(
                left: 195,
                top: 0,
                child: RoleCard(
                  label: 'Patient',
                  description:
                  'Manage your medications, appointments and health history.',
                  descHeight: 60,
                  image: kPatientFile,
                  selected: role == 'Patient',
                  onTap: () => setState(() => role = 'Patient'),
                ),
              ),
              Positioned(
                left: 0,
                top: 303,
                width: 370,
                child: GestureDetector(
                  onTapDown: (_) => setState(() => pressed = true),
                  onTapUp: (_) => setState(() => pressed = false),
                  onTapCancel: () => setState(() => pressed = false),
                  onTap: role == null
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                           SignUpScreen(isDoctor: role == 'Doctor'),
                  )),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: role == null
                          ? cBtnInactive
                          : (pressed ? cBtnPressed : cBtnActive),
                      borderRadius: BorderRadius.circular(56),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Continue', style: t(20, color: Colors.white)),
                        const SizedBox(width: 12),
                        const Icon(Icons.arrow_forward, color: Colors.white, size: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    ),
  );
}

class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.label,
    required this.description,
    required this.descHeight,
    required this.image,
    required this.selected,
    required this.onTap,
  });
  final String label, description, image;
  final double descHeight;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 175,
      height: 271,
      // 21 on the sides gives the text exactly 133 px (175 - 2 * 21),
      // the width used in Figma.
      padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      // The border is only painted on top, so selecting a card never
      // changes the space the text has (no re-wrapping).
      foregroundDecoration: selected
          ? BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cRing1, width: 2),
      )
          : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: SizedBox(
                  width: 107,
                  height: 107,
                  child: asset(image,
                      fallback: const ColoredBox(
                          color: Color(0xFFD5E7E8),
                          child: Icon(Icons.person, size: 60, color: cTeal))),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 133,
                height: 24,
                child: Text(label,
                    textAlign: TextAlign.center,
                    style: t(20, w: FontWeight.w500, color: cText)),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: BoxConstraints(
                    minWidth: 133, maxWidth: 133, minHeight: descHeight),
                child: Text(description,
                    textAlign: TextAlign.center,
                    style: t(12, w: FontWeight.w500,
                        color: const Color.fromRGBO(7, 40, 41, 0.45))),
              ),
            ],
          ),
          if (selected)
            Positioned(
              left: 133 - 21,
              top: 10 - 24,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: cBadge, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 16, color: Colors.white),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Pale wave behind the logo (Group 12 in Figma, 402 x 328).
class WavePainter extends CustomPainter {
  const WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Vector 2: big background shape.
    final big = Path()
      ..moveTo(0, 279.42233)
      ..cubicTo(23.5, 289.57966, 62.70742, 304.35133, 137, 292.07106)
      ..cubicTo(217, 278.84737, 242.29342, 275.93576, 304.5, 316.46971)
      ..cubicTo(334.5, 336.01777, 397, 323.75232, 402, 316.46971)
      ..lineTo(402, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(big, Paint()..color = const Color(0xFFD5E7E8));

    // Vector 4: the lobe on the right, with its linear gradient.
    canvas.save();
    canvas.translate(295.5, 163.17158);
    final lobe = Path()
      ..moveTo(106.5, 0)
      ..cubicTo(94.33333, 4.89087, 71.7, 39.37148, 54.5, 89.25833)
      ..cubicTo(37.3, 139.14517, 8.16667, 139.83806, 0, 147.58193)
      ..cubicTo(26, 169.40743, 77, 169.40743, 106.5, 153.81779)
      ..lineTo(106.5, 0)
      ..close();
    canvas.drawPath(
      lobe,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(85.5, 6.73),
          const Offset(54.5, 208.19),
          const [Color(0xFFB7D8D9), Color(0xFFD5E7E8)],
          const [0.08409, 1.0],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WavePainter old) => false;
}

/// Stand-in for heart.png (glossy teal heart + rising bars + arrow), drawn in
/// code so the screen looks right even before the real picture is added.
/// Drawn in the picture's own 255 x 281 box.
class HeartPainter extends CustomPainter {
  const HeartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 255, size.height / 281);

    // Rising bars.
    const heights = [60.0, 88.0, 120.0, 156.0];
    for (var i = 0; i < 4; i++) {
      final x = 36.0 + i * 50;
      final h = heights[i];
      final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 268 - h, 38, h), const Radius.circular(7));
      canvas.drawRRect(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFD7DCDC)],
          ).createShader(r.outerRect),
      );
    }

    // Arrow going up and to the right.
    final arrow = Path()
      ..moveTo(14, 178)
      ..cubicTo(70, 150, 140, 90, 205, 42);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round,
    );
    final head = Path()
      ..moveTo(238, 18)
      ..lineTo(196, 22)
      ..lineTo(222, 62)
      ..close();
    canvas.drawPath(head, Paint()..color = Colors.white);

    // Heart.
    const cx = 120.0, cy = 118.0, w = 150.0, h = 138.0;
    final heart = Path()
      ..moveTo(cx, cy + h / 2)
      ..cubicTo(cx - w * .62, cy + h * .08, cx - w * .52, cy - h * .6, cx, cy - h * .2)
      ..cubicTo(cx + w * .52, cy - h * .6, cx + w * .62, cy + h * .08, cx, cy + h / 2)
      ..close();
    canvas.drawShadow(heart, const Color(0x66000000), 8, false);
    canvas.drawPath(
      heart,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.5),
          radius: 1.0,
          colors: [Color(0xFF2E9193), Color(0xFF0B5154), Color(0xFF053B3D)],
        ).createShader(Rect.fromLTWH(cx - w / 2, cy - h / 2, w, h)),
    );
    // Gloss.
    canvas.drawOval(
      Rect.fromLTWH(cx - w * .36, cy - h * .36, w * .3, h * .2),
      Paint()..color = const Color(0x33FFFFFF),
    );
    // Pulse line on the heart.
    final pulse = Path()
      ..moveTo(cx - 52, cy + 4)
      ..lineTo(cx - 24, cy + 4)
      ..lineTo(cx - 10, cy - 24)
      ..lineTo(cx + 8, cy + 30)
      ..lineTo(cx + 22, cy - 6)
      ..lineTo(cx + 52, cy - 6);
    canvas.drawPath(
      pulse,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HeartPainter old) => false;
}


