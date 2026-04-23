import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class CertificateView extends StatefulWidget {
  final String filePath;

  CertificateView({required this.filePath});

  @override
  _CertificateViewState createState() => _CertificateViewState();
}

class _CertificateViewState extends State<CertificateView> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  Future<void> _loadFile() async {
    if (widget.filePath.startsWith('http')) {
      // Download the file if it's a remote URL
      try {
        String fileName = path.basename(widget.filePath);
        var dir = await getApplicationDocumentsDirectory();
        String savePath = path.join(dir.path, fileName);

        var response = await http.get(Uri.parse(widget.filePath));

        if (response.statusCode == 200) {
          File file = File(savePath);
          await file.writeAsBytes(response.bodyBytes);

          setState(() {
            localPath = savePath;
            isLoading = false;
          });
        } else {
          throw Exception('Failed to load file');
        }
      } catch (e) {
        print('Error downloading file: $e');
        setState(() {
          isLoading = false;
        });
      }
    } else {
      // If it's already a local path, use it directly
      setState(() {
        localPath = widget.filePath;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text(
          'Certificate',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : localPath == null
                ? const Text('Error loading file')
                : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    String fileExtension = path.extension(localPath!).toLowerCase();

    return fileExtension == '.pdf'
        ? PDFView(
            filePath: localPath!,
            onPageError: (page, error) {
              print('Error while loading page $page: $error');
            },
            onError: (error) {
              print('Error loading PDF: $error');
            },
          )
        : Image.file(
            File(localPath!),
            errorBuilder: (context, error, stackTrace) {
              return Text('Error loading image: $error');
            },
          );
  }
}
