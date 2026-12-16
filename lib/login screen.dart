// MedTrace: login screen (patient and doctor), in its own file.
// Reuses colours / t() from main.dart and FormBox, EyePainter, ChevronPainter
// from signup_screen.dart.
//
// Header pictures (put them in your images folder, see the notes in the chat):
//   login_patient_header.png   login_doctor_header.png
// Without them a plain teal header is drawn instead.

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'main.dart'; // t(), asset(), cText, cBtnActive, cBtnPressed, cRing1
import 'signup screen.dart';


const kLoginHeaderPatient = 'login_patient_header.png';
const kLoginHeaderDoctor = 'login_doctor_header.png';

// Vertical positions in the 402 x 874 design (bigger number = lower).
const kLoginBtnTop = 652.0;
const kCreateBtnTop = 735.0;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.isDoctor});
  final bool isDoctor;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool hidePass = true;
  bool emailErr = false, passErr = false;
  bool loginPressed = false, createPressed = false;

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  void _login() {
    setState(() {
      emailErr = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.text.trim());
      passErr = pass.text.isEmpty;
    });
    if (emailErr || passErr) return;
    if (widget.isDoctor) {
      _showSuccessThenContinue();
    } else {
      _goNext();
    }
  }

  /// Doctor: white "Successful! Welcome back, Doctor" card for ~2 seconds.
  Future<void> _showSuccessThenContinue() async {
    FocusScope.of(context).unfocus();
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0x66000000),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => const Center(
        child: Material(
          color: Colors.transparent,
          child: SuccessCard(text: 'Successful! Welcome back, Doctor'),
        ),
      ),
    );
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;
    Navigator.of(context).pop(); // close the card
    _goNext();
  }

  // Next screens in Figma (doctor home / "What's bothering you?") are not built yet.
  void _goNext() => Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      body: Center(
        child: Text(
          widget.isDoctor ? 'Doctor home: next step' : 'What\'s bothering you?: next step',
          style: t(20, w: FontWeight.w500, color: cText),
        ),
      ),
    ),
  ));

  void _createAccount() => Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => SignUpScreen(isDoctor: widget.isDoctor)));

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

  Widget _pill({
    required double top,
    required Color color,
    required Widget child,
    required VoidCallback onTap,
    required ValueChanged<bool> onPress,
    Border? border,
  }) =>
      Positioned(
        left: 16,
        top: top,
        width: 370,
        height: 52,
        child: GestureDetector(
          onTapDown: (_) => onPress(true),
          onTapUp: (_) => onPress(false),
          onTapCancel: () => onPress(false),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color,
              border: border,
              borderRadius: BorderRadius.circular(75),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [child]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final doctor = widget.isDoctor;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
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
                    // Illustration + white wave (one picture exported from Figma).
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 402,
                      height: 297.4,
                      child: asset(doctor ? kLoginHeaderDoctor : kLoginHeaderPatient,
                          fit: BoxFit.fill,
                          fallback: const CustomPaint(painter: LoginHeaderFallbackPainter())),
                    ),
                    // Back button: the white circle + chevron exported from Figma.
                    Positioned(
                      left: 16,
                      top: 62,
                      width: 32,
                      height: 32,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Image.memory(_backBytes,
                            fit: BoxFit.fill, filterQuality: FilterQuality.high),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: 135,
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: 'Med', style: t(16, w: FontWeight.w700, color: cText)),
                        TextSpan(text: 'Trace', style: t(16, color: cText)),
                      ])),
                    ),
                    Positioned(
                      left: 16,
                      top: 161,
                      width: 134,
                      child: Text('Better insights, Healthier tomorrows',
                          style: t(11, color: const Color.fromRGBO(0, 0, 0, 0.57))),
                    ),
                    Positioned(
                      left: 16,
                      top: 291,
                      child: Text(doctor ? 'DOCTOR LOGIN' : 'PATIENT LOGIN',
                          style: t(12, color: cHint)),
                    ),
                    Positioned(
                      left: 16,
                      top: 312,
                      child: Text(
                          doctor ? 'Welcome Back, Doctor' : 'Welcome Back, Patient',
                          style: t(24, w: FontWeight.w600, color: cText)),
                    ),
                    Positioned(
                      left: 16,
                      top: 347,
                      width: 220,
                      child: Text(
                        doctor
                            ? 'Login to access your patients, records and insights'
                            : 'Login to manage your appointments, medications and health history.',
                        style: t(12, color: cHint),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: 409,
                      width: 370,
                      child: _group(
                        'Email Address',
                        FormBox(
                          error: emailErr,
                          child: Row(children: [
                            _input(email, 'Example.gmail.com',
                                keyboard: TextInputType.emailAddress,
                                onChanged: () => setState(() => emailErr = false)),
                          ]),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: 507,
                      width: 370,
                      child: _group(
                        'Password',
                        FormBox(
                          error: passErr,
                          child: Row(children: [
                            _input(pass, '********',
                                obscure: hidePass,
                                onChanged: () => setState(() => passErr = false)),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() => hidePass = !hidePass),
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CustomPaint(painter: EyePainter(off: hidePass)),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 284,
                      top: 605,
                      child: GestureDetector(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Reset password: next step'))),
                        child: Text('Forgot password?', style: t(12, color: cText)),
                      ),
                    ),
                    // Login (filled).
                    _pill(
                      top: kLoginBtnTop,
                      color: loginPressed ? cBtnPressed : cBtnActive,
                      onTap: _login,
                      onPress: (v) => setState(() => loginPressed = v),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('Login', style: t(16, w: FontWeight.w500, color: Colors.white)),
                        const SizedBox(width: 16),
                        const Icon(Icons.arrow_forward, color: Colors.white, size: 24),
                      ]),
                    ),
                    // OR divider.
                    Positioned(
                      left: 16,
                      top: 710,
                      width: 370,
                      child: Row(children: [
                        Container(width: 157, height: 1, color: const Color.fromRGBO(7, 40, 41, 0.35)),
                        const SizedBox(width: 17),
                        Text('OR', style: t(16, w: FontWeight.w500, color: cHint)),
                        const SizedBox(width: 17),
                        Expanded(
                            child: Container(
                                height: 1, color: const Color.fromRGBO(7, 40, 41, 0.35))),
                      ]),
                    ),
                    // Create new account (light fill, dark outline).
                    _pill(
                      top: kCreateBtnTop,
                      color: createPressed
                          ? const Color.fromRGBO(30, 114, 117, 0.61)
                          : const Color.fromRGBO(129, 189, 189, 0.35),
                      border: Border.all(
                          color: createPressed
                              ? const Color.fromRGBO(11, 90, 93, 0.8)
                              : cBtnPressed,
                          width: 1.0),
                      onTap: _createAccount,
                      onPress: (v) => setState(() => createPressed = v),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('Create new account',
                            style: t(16,
                                w: FontWeight.w500,
                                color: createPressed ? Colors.white : cText)),
                        const SizedBox(width: 16),
                        Icon(Icons.arrow_forward,
                            color: createPressed ? Colors.white : cText, size: 24),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Stand-in header (teal fade + white wave) used until the real picture
/// from Figma is added to the images folder.
class LoginHeaderFallbackPainter extends CustomPainter {
  const LoginHeaderFallbackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 402, sy = size.height / 298;
    canvas.save();
    canvas.scale(sx, sy);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 402, 298),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB7D8D9), Color(0xFFD5E7E8)],
        ).createShader(const Rect.fromLTWH(0, 0, 402, 298)),
    );
    final wave = Path()
      ..moveTo(0, 298)
      ..lineTo(0, 262)
      ..cubicTo(60, 244, 130, 250, 190, 272)
      ..cubicTo(250, 294, 330, 292, 402, 262)
      ..lineTo(402, 298)
      ..close();
    canvas.drawPath(wave, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LoginHeaderFallbackPainter old) => false;
}

/// Back button picture from Figma (96 x 96 px), embedded so it needs no asset entry.
final Uint8List _backBytes = base64Decode(_backB64);
const String _backB64 =
    'iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAAACXBIWXMAACE4AAAhOAFFljFgAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAOdEVYdFNvZnR3YXJlAEZpZ21hnrGWYwAABQhJREFUeAHtnYt52zgMgOGbwJmgygTXTFB3gssGkSeoPUHiCZJOEN0ETSeQO4GzgdQJ4g1QwKRSWdb74RA0/u9DFMePWAAJiCAJzcBREHFOh89WPpEEVuY5ybO3kuaOv0leWWaz2R4cZAaOYBV+S/KFZAFG2WPyauUXyZYMksKlw0onWZHEeH5ikpAkgEuDTnqBH6P0Kn6Q3ILP4N/WnqC7JCQh+Aad1DeSN5RDgj4YAo2rSVAuCUo0BH3pAI1f9YVnlBKs6YveoSx305YEXe4NaILsI/oPn+McRmKUgRia7hnD+IMnV0lJvo4xmPsHBkLK51TBDi5H+UxAEttzH8QgA9AXuAOj/NG6pCACkp3VQW96G4D+8Tc6RKBEpIsV9KRXDLDKfwIlz5piQmeddDaA7XIRKGWEZIT/u7yhkwFyAVep5oaM8Nr2xa1jgL3U/AFKEzF2GDW36gF24HFpl5pDSMH0hMZZuLY94B5U+V0IwOiskcYegCb/8QxKHxqDcq0BLjDFMDbsgm7qUhZNLkhdzzA4dj7WvaCyB6jrGRVO3G3LnqgzQALa+sciJQNclz1R6oJs6w9AGYugKl9U2gO09U8CB+Tr4tjgpAdo658MDshh8Y8nPUBb/6ScxIKjHoBmdVgAylRwLFjk/1B0QYNmd5RWHKUo3l2QHfUmoJyDqywY53vAApRzEWa/5A3ghfvZbDZwdXV1kPV6DY7y39EjNEsJxROGIfLp5OXh4QEdZZ43QIjCKVM+y3w+R0cJWfeZC/oCglkulxBFEQjjoPPMAINXeH0UTcq/u3M2tC0OP9EsqhVJldvJhJSPjjPPNlGIwwPlMws2wAqF4YnymRUb4AkF4ZHymSc2gJitRJ4pn3lhA8QoAA+Vz+wO+X90HE+VzyRsAKc31HmsfOYN0GFWq5XPyj8w4x/gKJzR3O/L17fyCFdg+uGEwZv0Pgqa0AAfcNoA5IIqn+PWz3kg8aDjQZj9PNTEAQ7SgnkTcRnqsREOl6E7FICnRohFpSI8NMKLuGScZ0Z4EpmO9sgIK7ETMp4YYSF6StIDI8yzsUCCQmkygsPrgnb5wViEgqkzgsPrgp5Z91kqYguC4bSEw8tPquASyu8GeAHhVBnBYcNsjx6hkKnJJngOgd0Oy/39PTpKnOk9vz+AU4+PoJyDJaXTI/4lbwC+JHoD5RxcZ+UL3ucD7I6NLShT8zNfO6I4IbMBZWqi/APdpnpe6repWr6DMhUnHqasB3Aw5l5wicVYp6S0YMdJD7DBWGPB+JTqVMvVnIdu5WosHqz5cIZKj1JpAFvhSXyOyAGibNRbRpuifZdaHX0MUmi4z0Dtyjj7Rme3mwtg03STh8alibb76NigO9/rXE+Gli6ehhTGLF1sP+grmLpnSj0pGL/fSldavn58pilfz9gP1vFBNcsuymc67w+wgUWvjE5Ztwm6RXpvM9EpzCN63T+GGbTPB7W+NLPs0/IzBm+0soGZb20SwGVxuDLs6vOL6K0M+5GCK7cyZOwXuYHLGDHzOd6MofxJQFN/LkH/4M2MIUgATRVG0Qt+C/A2rgCkgfJ7Q4KFWs8iQXmGYHfT+wadzoLuGyJBs2fO7wkoOsFbdGt7bIw+uJquoAnWIX7M0vgYHWjtzpQcQXOVsbDyL4xfTDYFs/iYd6a8tM3XT42zNV9sy/xsJSD5BGZxQGCPxZa7z0lK8tseOVXw6orCi/wBrK2N711bIAMAAAAASUVORK5CYII=';

/// White "Successful!" card shown to the doctor after logging in (Figma "Frame 100").
class SuccessCard extends StatelessWidget {
  const SuccessCard({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: 245,
    height: 174,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
              color: Color.fromRGBO(30, 114, 117, 0.21),
              shape: BoxShape.circle),
          child: const SizedBox(
              width: 38, height: 38, child: CustomPaint(painter: CheckPainter())),
        ),
        const SizedBox(height: 16),
        Text(text,
            textAlign: TextAlign.center,
            style: t(16, w: FontWeight.w500, color: cText)),
      ],
    ),
  );
}

/// Thick teal check mark (38 x 38).
class CheckPainter extends CustomPainter {
  const CheckPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final p = Path()
      ..moveTo(4 * k, 12 * k)
      ..lineTo(9 * k, 17 * k)
      ..lineTo(20 * k, 6 * k);
    canvas.drawPath(
      p,
      Paint()
        ..color = const Color(0xFF0B5A5D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6 * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CheckPainter old) => false;
}