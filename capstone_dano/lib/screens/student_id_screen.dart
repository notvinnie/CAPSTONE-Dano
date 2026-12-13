import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/rating_service.dart';
import '../data/student_id.dart';
import '../widgets/app_background.dart';
import '../widgets/app_theme.dart';
import '../widgets/panel.dart';
import 'targets_screen.dart';

/// Keeps only digits (max 9) and adds the dashes for 00-0000-000 as the
/// student types.
class _IdFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 9) digits = digits.substring(0, 9);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 6) buffer.write('-');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Asks for the student ID once, only to stop double ratings.
class StudentIdScreen extends StatefulWidget {
  const StudentIdScreen({super.key, required this.service});

  final RatingService service;

  @override
  State<StudentIdScreen> createState() => _StudentIdScreenState();
}

class _StudentIdScreenState extends State<StudentIdScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _continue() {
    final value = _controller.text;
    if (!StudentId.isValid(value)) {
      setState(() => _error = 'Enter your student ID in this format: 00-0000-000.');
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => TargetsScreen(
          service: widget.service,
          studentId: StudentId.normalize(value),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: pageBg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Panel(
                  title: 'Enter your student ID',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'This is only used to make sure you rate each teacher or event once. '
                        'It is scrambled before anything is saved, so your ratings cannot be traced back to you.',
                        style: TextStyle(color: muted, fontSize: 15, height: 1.4),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _controller,
                        autofocus: true,
                        maxLength: 11,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [_IdFormatter()],
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                        onSubmitted: (_) => _continue(),
                        decoration: InputDecoration(
                          hintText: '00-0000-000',
                          counterText: '',
                          errorText: _error,
                          prefixIcon: const Icon(Icons.badge_outlined, color: muted),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: _continue, child: const Text('Continue')),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
