import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/dish.dart';
import '../services/local_storage_service.dart';
import '../services/ocr_service.dart';
import '../services/openai_service.dart';
import '../utils/app_exception.dart';

class ScanProvider extends ChangeNotifier {
  ScanProvider(this._ocr, this._parser, this._localStorage)
      : _ocrText = _localStorage.readOcrText();

  final OcrService _ocr;
  final OpenAiService _parser;
  final LocalStorageService _localStorage;
  final ImagePicker _picker = ImagePicker();

  String _ocrText;
  String? _imagePath;
  bool _isScanning = false;
  bool _isParsing = false;
  String? _error;

  String get ocrText => _ocrText;
  String? get imagePath => _imagePath;
  bool get isScanning => _isScanning;
  bool get isParsing => _isParsing;
  bool get isBusy => _isScanning || _isParsing;
  String? get error => _error;

  Future<void> captureMenu() => _pickAndScan(ImageSource.camera);
  Future<void> chooseMenuImage() => _pickAndScan(ImageSource.gallery);

  Future<void> _pickAndScan(ImageSource source) async {
    _isScanning = true;
    _error = null;
    notifyListeners();
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2400,
      );
      if (file == null) return;
      _imagePath = file.path;
      _ocrText = await _ocr.extractText(file.path);
      await _localStorage.cacheOcrText(_ocrText);
    } catch (error) {
      _error = readableError(error);
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  void updateOcrText(String value) {
    _ocrText = value;
    _localStorage.cacheOcrText(value);
    notifyListeners();
  }

  Future<List<Dish>?> parseMenu() async {
    _isParsing = true;
    _error = null;
    notifyListeners();
    try {
      return await _parser.parseMenu(_ocrText);
    } catch (error) {
      _error = readableError(error);
      return null;
    } finally {
      _isParsing = false;
      notifyListeners();
    }
  }

  Future<void> clear() async {
    _ocrText = '';
    _imagePath = null;
    _error = null;
    await _localStorage.clearTemporaryData();
    notifyListeners();
  }
}
