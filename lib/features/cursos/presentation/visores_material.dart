import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/cursos_repositorio_simulado.dart';

Future<void> abrirMaterial(
  BuildContext context,
  MaterialAlumno material,
) async {
  switch (material.tipo) {
    case TipoMaterial.pdf:
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VisorPdfScreen(
            titulo: material.titulo,
            assetPath: material.assetPath,
          ),
        ),
      );
    case TipoMaterial.imagen:
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VisorImagenScreen(
            titulo: material.titulo,
            assetPath: material.assetPath,
          ),
        ),
      );
    case TipoMaterial.word:
    case TipoMaterial.powerpoint:
      await _abrirConAppExterna(context, material);
  }
}

Future<void> _abrirConAppExterna(
  BuildContext context,
  MaterialAlumno material,
) async {
  try {
    final byteData = await rootBundle.load(material.assetPath);
    final tempDir = await getTemporaryDirectory();
    final nombreArchivo = material.assetPath.split('/').last;
    final archivoTemp = File('${tempDir.path}/$nombreArchivo');
    await archivoTemp.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

    final uri = Uri.file(archivoTemp.path);
    final lanzado = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!lanzado && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se encontró una aplicación compatible para abrir este archivo.',
          ),
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo abrir ${material.titulo}: $e'),
        ),
      );
    }
  }
}

class VisorPdfScreen extends StatefulWidget {
  const VisorPdfScreen({
    super.key,
    required this.titulo,
    required this.assetPath,
  });

  final String titulo;
  final String assetPath;

  @override
  State<VisorPdfScreen> createState() => _VisorPdfScreenState();
}

class _VisorPdfScreenState extends State<VisorPdfScreen> {
  PdfControllerPinch? _pdfController;
  String? _errorCarga;

  @override
  void initState() {
    super.initState();
    try {
      _pdfController = PdfControllerPinch(
        document: PdfDocument.openAsset(widget.assetPath),
      );
    } catch (e) {
      _errorCarga = 'No se pudo inicializar el visor PDF: $e';
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget cuerpo;
    if (_errorCarga != null || _pdfController == null) {
      cuerpo = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorCarga ?? 'No se pudo cargar el PDF.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else {
      cuerpo = PdfViewPinch(
        controller: _pdfController!,
        builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(),
          errorBuilder: (_, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Error al renderizar PDF: $error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.titulo)),
      body: cuerpo,
    );
  }
}

class VisorImagenScreen extends StatelessWidget {
  const VisorImagenScreen({
    super.key,
    required this.titulo,
    required this.assetPath,
  });

  final String titulo;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No se pudo cargar la imagen de prueba.'),
            ),
          ),
        ),
      ),
    );
  }
}
