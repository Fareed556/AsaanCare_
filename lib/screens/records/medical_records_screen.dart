import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../data/dummy_records.dart';
import '../../models/medical_record.dart';
import '../../repositories/records_repository.dart';
import '../../theme/app_colors.dart';
import '../../utils/web_file_helper.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/filter_chip_bar.dart';

// Decorative PDF badge color not yet in AppColors.
const Color _pdfBadgeFg = Color(0xFFE53935);

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key, required this.repository});

  final RecordsRepository repository;

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  String _selectedTab = 'All';
  List<MedicalRecord> _records = [];
  bool _loading = true;

  List<MedicalRecord> get _filteredRecords =>
      MedicalRecordsData.filter(_records, _selectedTab);

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final records = await widget.repository.getRecords();
    if (!mounted) return;
    setState(() {
      _records = records;
      _loading = false;
    });
  }

  Future<void> _uploadRecord() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) return;

    final extension = _fileExtension(file.name);
    final type = MedicalRecordsData.typeFromExtension(extension);
    final title = _fileBaseName(file.name);

    final record = MedicalRecord(
      id: 'upload-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      type: type,
      date: DateTime.now(),
      fileSizeLabel: MedicalRecordsData.formatFileSize(file.size),
      fileType: MedicalRecordsData.fileTypeFromExtension(extension),
      icon: MedicalRecordsData.iconForType(type),
      iconColor: MedicalRecordsData.iconColorForType(type),
      iconBackground: MedicalRecordsData.iconBackgroundForType(type),
      fileBytes: bytes,
      mimeType: MedicalRecordsData.mimeFromExtension(extension),
    );

    await widget.repository.uploadRecord(record);
    await _loadRecords();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Record uploaded successfully',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static String _fileExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == fileName.length - 1) return '';
    return fileName.substring(dotIndex + 1);
  }

  static String _fileBaseName(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex <= 0) return fileName;
    return fileName.substring(0, dotIndex);
  }

  Future<void> _previewRecord(MedicalRecord record) async {
    if (!record.isUploaded) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Sample Record',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'This is a sample record — preview available for uploaded files only.',
            style: GoogleFonts.poppins(color: AppColors.grey, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'OK',
                style: GoogleFonts.poppins(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    if (kIsWeb) {
      previewFileBytes(
        record.fileBytes!,
        record.mimeType ?? 'application/octet-stream',
      );
    } else {
      // TODO: mobile preview when emulator is available.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Preview on mobile coming soon',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _downloadRecord(MedicalRecord record) async {
    if (kIsWeb) {
      if (record.isUploaded && record.fileBytes != null) {
        final ext = record.fileType.toLowerCase();
        downloadFileBytes(
          record.fileBytes!,
          record.mimeType ?? 'application/octet-stream',
          '${record.title}.$ext',
        );
      } else {
        final content =
            'AsaanCare Sample Record\nTitle: ${record.title}\nDate: ${record.date}\nNote: Connect backend to download real file.';
        downloadTextFile(content, '${record.title}.txt');
      }
    } else {
      // TODO: mobile download via path_provider when emulator is available.
      await widget.repository.downloadRecord(record);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          kIsWeb ? 'Download started' : 'Saved to Downloads',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = _filteredRecords;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Medical Records',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilterChipBar(
            chips: MedicalRecordsData.filterTabs,
            selected: _selectedTab,
            onSelected: (tab) => setState(() => _selectedTab = tab),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.03),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: records.isEmpty
                        ? Center(
                            key: ValueKey<String>('empty-$_selectedTab'),
                            child: Text(
                              'No records in $_selectedTab',
                              style:
                                  GoogleFonts.poppins(color: AppColors.grey),
                            ),
                          )
                        : ListView.builder(
                            key: ValueKey<String>('list-$_selectedTab'),
                            padding:
                                const EdgeInsets.fromLTRB(20, 4, 20, 16),
                            itemCount: records.length,
                            itemBuilder: (context, index) {
                              final record = records[index];
                              return _RecordCard(
                                record: record,
                                onTap: () => _previewRecord(record),
                                onDownload: () => _downloadRecord(record),
                              );
                            },
                          ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: PrimaryButton(
              label: 'Upload New Record',
              icon: Iconsax.document_upload,
              onPressed: _uploadRecord,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.onTap,
    required this.onDownload,
  });

  final MedicalRecord record;
  final VoidCallback onTap;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${record.date.day} ${_monthShort(record.date.month)} ${record.date.year}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.dark.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: record.iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(record.icon, color: record.iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    dateLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    record.fileType,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _pdfBadgeFg,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  record.fileSizeLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
            IconButton(
              onPressed: onDownload,
              icon: const Icon(Iconsax.document_download, size: 20),
              color: AppColors.primary,
              tooltip: 'Download',
            ),
          ],
        ),
      ),
    );
  }

  static String _monthShort(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }
}
