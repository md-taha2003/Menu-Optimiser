import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/scan_provider.dart';
import '../widgets/app_drawer.dart';
import 'menu_review_screen.dart';

class MenuScanScreen extends StatefulWidget {
  const MenuScanScreen({super.key});

  @override
  State<MenuScanScreen> createState() => _MenuScanScreenState();
}

class _MenuScanScreenState extends State<MenuScanScreen> {
  final _textController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _textController.text = context.read<ScanProvider>().ocrText;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _scan({required bool camera}) async {
    final scan = context.read<ScanProvider>();
    if (camera) {
      await scan.captureMenu();
    } else {
      await scan.chooseMenuImage();
    }
    if (mounted) _textController.text = scan.ocrText;
  }

  Future<void> _parse() async {
    final scan = context.read<ScanProvider>();
    scan.updateOcrText(_textController.text);
    final dishes = await scan.parseMenu();
    if (!mounted || dishes == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MenuReviewScreen(dishes: dishes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scan = context.watch<ScanProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Menu')),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton.icon(
            onPressed: scan.isBusy ? null : () => _scan(camera: true),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Capture Menu'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: scan.isBusy ? null : () => _scan(camera: false),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Use Existing Photo'),
          ),
          if (scan.isBusy) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(
              semanticsLabel:
                  scan.isScanning ? 'Reading menu text' : 'Parsing menu',
            ),
          ],
          if (scan.error != null) ...[
            const SizedBox(height: 16),
            Text(
              scan.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (scan.imagePath != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(scan.imagePath!),
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            onChanged: scan.updateOcrText,
            minLines: 8,
            maxLines: 18,
            decoration: const InputDecoration(
              labelText: 'Extracted text',
              alignLabelWithHint: true,
              hintText: 'Capture a menu to extract its text.',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: scan.isBusy || _textController.text.trim().isEmpty
                ? null
                : _parse,
            icon: const Icon(Icons.auto_awesome_outlined),
            label: const Text('Build Dish List'),
          ),
        ],
      ),
    );
  }
}
