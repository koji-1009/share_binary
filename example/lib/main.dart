import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_binary/share_binary.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MyHomePage());
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  static const _shareBinary = ShareBinary();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plugin example app')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (label, asset) in const [
            ('Share Image', 'image.png'),
            ('Share PDF', 'pdf.pdf'),
            ('Share Word(doc)', 'word.doc'),
            ('Share Word(docx)', 'word.docx'),
          ]) ...[
            _Button(
              label: label,
              onPressed: () async {
                final data = await rootBundle.load('assets/$asset');
                await _shareBinary.shareBinary(
                  bytes: data.buffer.asUint8List(
                    data.offsetInBytes,
                    data.lengthInBytes,
                  ),
                  filename: asset,
                  chooserTitle: label,
                );
              },
            ),
            const SizedBox(height: 16),
          ],
          _Button(
            label: 'Share URI',
            onPressed: () => _shareBinary.shareUri(
              uri: Uri.parse('https://www.google.com/'),
              chooserTitle: 'Share URI',
            ),
          ),
          const SizedBox(height: 16),
          _Button(label: 'Clear cache', onPressed: _shareBinary.clearCache),
        ],
      ),
    );
  }
}

/// A button that runs [onPressed] and shows an error when it fails.
class _Button extends StatelessWidget {
  const _Button({required this.label, required this.onPressed});

  final String label;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await onPressed();
        } on Exception catch (e) {
          messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
        }
      },
      child: Text(label),
    );
  }
}
