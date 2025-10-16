import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadPage extends StatefulWidget {
  final String userEmail;

  const UploadPage({Key? key, required this.userEmail}) : super(key: key);

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  bool _isUploading = false;
  String _statusMessage = '';

  Future<void> _uploadFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null) {
        setState(() => _statusMessage = 'No se seleccionó ningún archivo.');
        return;
      }

      setState(() => _isUploading = true);

      final supabase = Supabase.instance.client;
      final file = result.files.first;

      Uint8List? fileBytes = file.bytes;

      if (fileBytes == null) {
        setState(
          () => _statusMessage =
              'Error: no se pudieron leer los bytes del archivo.',
        );
        return;
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';

      final response = await supabase.storage
          .from('pdfs')
          .uploadBinary(
            fileName,
            fileBytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
              contentType: 'application/pdf',
            ),
          );

      if (response.isEmpty) {
        setState(() {
          _statusMessage =
              '❌ Error al subir el archivo. Verifica permisos o bucket.';
          _isUploading = false;
        });
        return;
      }

      setState(() {
        _isUploading = false;
        _statusMessage = '✅ Archivo subido correctamente: $fileName';
      });
    } catch (e) {
      setState(() {
        _isUploading = false;
        _statusMessage = '❌ Error al subir el archivo: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Subir PDF"),
        backgroundColor: Colors.indigo.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.upload_file),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF8F3FF),
      body: Center(
        child: Card(
          color: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(32),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  size: 64,
                  color: Colors.indigo,
                ),
                const SizedBox(height: 20),
                Text(
                  'Bienvenido, ${widget.userEmail}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : _uploadFile,
                  icon: const Icon(Icons.upload_file),
                  label: Text(_isUploading ? "Subiendo..." : "Seleccionar PDF"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_statusMessage.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statusMessage,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
