import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../viewmodels/digitalizacion_viewmodel.dart';
import '../widgets/primary_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _showPickSource(BuildContext context, DigitalizacionViewModel vm) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Seleccionar imagen', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Cámara'),
                onTap: vm.isBusy
                    ? null
                    : () {
                        Navigator.pop(context);
                        vm.pickAndPrepareFromCamera();
                      },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galería'),
                onTap: vm.isBusy
                    ? null
                    : () {
                        Navigator.pop(context);
                        vm.pickAndPrepareFromGallery();
                      },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _showConfigDestino(BuildContext context) {
    final vm = context.read<DigitalizacionViewModel>();
    final driveCtrl = TextEditingController(text: vm.driveFolderInput);
    final sheetsCtrl = TextEditingController(text: vm.sheetsInput);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Consumer<DigitalizacionViewModel>(
              builder: (ctx, vmLocal, _) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Configurar destino',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),

                      // DRIVE
                      const Text('Google Drive (carpeta destino)',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: driveCtrl,
                        enabled: !vmLocal.isBusy,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: 'Pega link o ID de carpeta',
                          hintText: 'https://drive.google.com/drive/folders/...',
                          helperText: vmLocal.driveFolderId.isEmpty
                              ? 'Se detectará automáticamente el Folder ID.'
                              : 'Folder ID detectado: ${vmLocal.driveFolderIdShort}',
                        ),
                        onChanged: vmLocal.setDriveFolderInput,
                      ),
                      const SizedBox(height: 10),

                      PrimaryButton(
                        text: 'Cargar carpetas (opcional)',
                        icon: Icons.folder_open,
                        isSecondary: true,
                        loading: vmLocal.status == DigitalizacionStatus.loadingFolders,
                        onPressed: vmLocal.isBusy ? null : vmLocal.loadDriveFolders,
                      ),
                      const SizedBox(height: 10),

                      if (vmLocal.folders.isNotEmpty) ...[
                        DropdownButtonFormField(
                          value: vmLocal.selectedFolder,
                          items: vmLocal.folders
                              .map((f) => DropdownMenuItem(value: f, child: Text(f.name)))
                              .toList(),
                          onChanged: vmLocal.isBusy ? null : vmLocal.setSelectedFolder,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            labelText: 'Seleccionar carpeta (si aparece)',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          vmLocal.selectedFolder == null
                              ? 'Tip: si no lista carpetas, pega el link/ID arriba.'
                              : 'Seleccionada: ${vmLocal.selectedFolder!.name}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ] else ...[
                        const Text(
                          'Si no aparecen carpetas, es normal por permisos. Pega el link/ID de la carpeta.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],

                      const Divider(height: 28),

                      // SHEETS
                      const Text('Google Sheets', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: sheetsCtrl,
                        enabled: !vmLocal.isBusy,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: 'Pega link o Spreadsheet ID',
                          hintText: 'https://docs.google.com/spreadsheets/d/...',
                          helperText: vmLocal.sheetsId.isEmpty
                              ? 'Se detectará automáticamente el Spreadsheet ID.'
                              : 'Spreadsheet ID detectado: ${vmLocal.sheetsIdShort}',
                        ),
                        onChanged: vmLocal.setSheetsInput,
                      ),
                      const SizedBox(height: 10),

                      const _BannerInfo(
                        text:
                            'Destino se guarda automáticamente. La próxima vez ya no pegarás links.',
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              text: 'Borrar guardado',
                              icon: Icons.delete_outline,
                              isSecondary: true,
                              onPressed: vmLocal.isBusy
                                  ? null
                                  : () async {
                                      await vmLocal.clearSavedSettings();
                                      Navigator.pop(context);
                                    },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: PrimaryButton(
                              text: 'Listo',
                              icon: Icons.check,
                              onPressed: vmLocal.isBusy
                                  ? null
                                  : () async {
                                      // asegura última escritura y guarda ya
                                      vmLocal.setDriveFolderInput(driveCtrl.text);
                                      vmLocal.setSheetsInput(sheetsCtrl.text);
                                      await vmLocal.saveSettingsNow();
                                      Navigator.pop(context);
                                    },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DigitalizacionViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digitalizador'),
        actions: [
          IconButton(
            tooltip: 'Configurar destino',
            onPressed: vm.isBusy ? null : () => _showConfigDestino(context),
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            tooltip: 'Limpiar imagen',
            onPressed: vm.isBusy ? null : vm.resetFlowOnly,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (vm.stage != null) ...[
              _BannerInfo(text: vm.stage!),
              const SizedBox(height: 12),
            ],
            if (vm.status == DigitalizacionStatus.error && vm.error != null) ...[
              _BannerError(text: vm.error!),
              const SizedBox(height: 12),
            ],

            // CARD: IMAGEN
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Imagen',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 10),
                    PrimaryButton(
                      text: 'Seleccionar imagen (Cámara o Galería)',
                      icon: Icons.add_a_photo,
                      loading: vm.status == DigitalizacionStatus.picking ||
                          vm.status == DigitalizacionStatus.processing,
                      onPressed: vm.isBusy ? null : () => _showPickSource(context, vm),
                    ),
                    const SizedBox(height: 12),
                    if (vm.processedFile != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(vm.processedFile!, height: 220, fit: BoxFit.cover),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        vm.processedKbLabel(minKb: AppConstants.minKb, maxKb: AppConstants.maxKb),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: vm.isUnderMaxKb ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Regla simple: si queda <= 100 KB está OK (ideal 50–100 KB).',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // CARD: DESTINO
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Destino',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 10),
                    _DestinoLine(
                      title: 'Drive Folder',
                      value: vm.driveFolderId.isEmpty ? 'No configurado' : vm.driveFolderIdShort,
                      ok: vm.driveFolderId.isNotEmpty,
                    ),
                    const SizedBox(height: 6),
                    _DestinoLine(
                      title: 'Spreadsheet',
                      value: vm.sheetsId.isEmpty ? 'No configurado' : vm.sheetsIdShort,
                      ok: vm.sheetsId.isNotEmpty,
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      text: 'Configurar destino',
                      icon: Icons.tune,
                      isSecondary: true,
                      onPressed: vm.isBusy ? null : () => _showConfigDestino(context),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // CARD: EJECUTAR
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ejecutar',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 10),
                    PrimaryButton(
                      text: 'Subir a Drive → OCR → Guardar en Sheets',
                      icon: Icons.play_arrow,
                      loading: vm.status == DigitalizacionStatus.running,
                      onPressed: vm.canRun ? vm.runFlow : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      vm.canRun
                          ? 'Listo para ejecutar.'
                          : 'Falta: imagen + destino (Drive/Sheets) y que sea <= 100 KB.',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // RESULTADO
            if (vm.result != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Resultado',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 10),
                      Text('Drive: ${vm.result!.driveFileName}'),
                      Text('Drive ID: ${vm.result!.driveFileId}'),
                      if (vm.result!.driveWebViewLink != null)
                        Text('Link: ${vm.result!.driveWebViewLink}'),
                      const SizedBox(height: 10),
                      Text('Sheets: ${vm.result!.sheetsStatus ?? "OK"}'),
                      const SizedBox(height: 10),
                      const Text('Texto OCR (vista previa):',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Text(
                          (vm.result!.ocrText.isEmpty)
                              ? '(sin texto detectado)'
                              : vm.result!.ocrText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BannerInfo extends StatelessWidget {
  final String text;
  const _BannerInfo({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _BannerError extends StatelessWidget {
  final String text;
  const _BannerError({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _DestinoLine extends StatelessWidget {
  final String title;
  final String value;
  final bool ok;

  const _DestinoLine({
    required this.title,
    required this.value,
    required this.ok,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 95, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
        Expanded(
          child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 8),
        Icon(ok ? Icons.check_circle : Icons.info, size: 18, color: ok ? Colors.green : Colors.black45),
      ],
    );
  }
}
