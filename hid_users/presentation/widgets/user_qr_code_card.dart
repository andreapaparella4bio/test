import 'dart:html' show AnchorElement;
import 'dart:typed_data';
import 'package:cds_web_app/clean/core/common/widgets/ui/badge.dart' as ui;
import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user_qr_code.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

/// Modern card widget for displaying user QR code with download/print functionality
class UserQRCodeCard extends StatefulWidget {
  final UserQRCode qrCode;

  const UserQRCodeCard({
    super.key,
    required this.qrCode,
  });

  @override
  State<UserQRCodeCard> createState() => _UserQRCodeCardState();
}

class _UserQRCodeCardState extends State<UserQRCodeCard> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isDownloading = false;
  bool _isPrinting = false;

  ui.BadgeVariant _getStatusVariant() {
    if (widget.qrCode.isExpired) return ui.BadgeVariant.secondary;
    if (widget.qrCode.isActive) return ui.BadgeVariant.success;
    return ui.BadgeVariant.warning;
  }

  String _getStatusLabel() {
    if (widget.qrCode.isExpired) return 'Expired';
    if (widget.qrCode.isActive) return 'Active';
    return 'Pending';
  }

  Future<void> _downloadQRCode() async {
    setState(() => _isDownloading = true);

    try {
      final image = await _screenshotController.capture();
      if (image != null) {
        final bytes = image.toList();
        _saveFile(
          bytes,
          'qr_code_${widget.qrCode.assignedUser}_${DateTime.now().millisecondsSinceEpoch}.png',
        );
      }
    } catch (e) {
      print('[UserQRCodeCard] Error downloading QR code: $e');
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  Future<void> _printQRCode() async {
    setState(() => _isPrinting = true);

    try {
      final image = await _screenshotController.capture();
      if (image != null) {
        await Printing.layoutPdf(
          onLayout: (format) async {
            return _generatePdf(image);
          },
        );
      }
    } catch (e) {
      print('[UserQRCodeCard] Error printing QR code: $e');
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
      }
    }
  }

  Future<Uint8List> _generatePdf(Uint8List imageBytes) async {
    final pdf = pw.Document();
    final image = pw.MemoryImage(imageBytes);

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                'User QR Code',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 20),
              pw.Image(image, width: 300, height: 300),
              pw.SizedBox(height: 20),
              pw.Text(
                'User: ${widget.qrCode.assignedUser}',
                style: const pw.TextStyle(fontSize: 14),
              ),
              pw.Text(
                'Valid: ${DateFormat('dd/MM/yyyy HH:mm').format(widget.qrCode.startDate)} - ${DateFormat('dd/MM/yyyy HH:mm').format(widget.qrCode.expirationDate)}',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );

    return pdf.save();
  }

  void _saveFile(List<int> bytes, String filename) {
    AnchorElement()
      ..href = '${Uri.dataFromBytes(bytes)}'
      ..download = filename
      ..style.display = 'none'
      ..click();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Palette.white,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMD,
        side: BorderSide(color: Palette.grey300, width: 1),
      ),
      child: Padding(
        padding: AppSpacing.paddingLG,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Palette.infoLight,
                        borderRadius: AppSpacing.borderRadiusSM,
                      ),
                      child: Icon(
                        Icons.qr_code_2,
                        color: Palette.info,
                        size: 20,
                      ),
                    ),
                    AppSpacing.gapHorizontalSM,
                    Text(
                      'QR Code Access',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                ui.Badge(
                  label: _getStatusLabel(),
                  variant: _getStatusVariant(),
                  dot: true,
                ),
              ],
            ),
            AppSpacing.gapVerticalMD,

            // QR Code display
            Screenshot(
              controller: _screenshotController,
              child: Container(
                padding: AppSpacing.paddingMD,
                decoration: BoxDecoration(
                  color: Palette.white,
                  borderRadius: AppSpacing.borderRadiusSM,
                  border: Border.all(color: Palette.grey200),
                ),
                child: Column(
                  children: [
                    Center(
                      child: QrImageView(
                        data: widget.qrCode.qrCode,
                        version: QrVersions.auto,
                        size: 200.0,
                        backgroundColor: Palette.white,
                      ),
                    ),
                    AppSpacing.gapVerticalSM,
                    Text(
                      widget.qrCode.qrCode,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontFamily: 'monospace',
                        color: Palette.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.gapVerticalMD,

            // QR Code information
            _buildInfoRow(
              icon: Icons.person_outline,
              label: 'Assigned User',
              value: widget.qrCode.assignedUser,
            ),
            AppSpacing.gapVerticalSM,
            _buildInfoRow(
              icon: Icons.person,
              label: 'Assigned By',
              value: widget.qrCode.assigner,
            ),
            AppSpacing.gapVerticalSM,
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: 'Valid From',
              value: DateFormat('dd/MM/yyyy HH:mm').format(widget.qrCode.startDate),
            ),
            AppSpacing.gapVerticalSM,
            _buildInfoRow(
              icon: Icons.event_busy,
              label: 'Valid Until',
              value: DateFormat('dd/MM/yyyy HH:mm').format(widget.qrCode.expirationDate),
            ),
            AppSpacing.gapVerticalSM,
            _buildInfoRow(
              icon: Icons.access_time,
              label: 'Created',
              value: DateFormat('dd/MM/yyyy HH:mm').format(widget.qrCode.timestamp),
            ),
            AppSpacing.gapVerticalLG,

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isDownloading ? null : _downloadQRCode,
                    icon: _isDownloading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Palette.primary,
                            ),
                          )
                        : const Icon(Icons.download, size: 18),
                    label: Text(
                      _isDownloading ? 'Downloading...' : 'Download',
                      style: AppTextStyles.button,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.primary,
                      side: BorderSide(color: Palette.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                AppSpacing.gapHorizontalSM,
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isPrinting ? null : _printQRCode,
                    icon: _isPrinting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Palette.white,
                            ),
                          )
                        : const Icon(Icons.print, size: 18),
                    label: Text(
                      _isPrinting ? 'Printing...' : 'Print',
                      style: AppTextStyles.button,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.primary,
                      foregroundColor: Palette.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Palette.textSecondary),
        AppSpacing.gapHorizontalXS,
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: Palette.textSecondary,
            ),
          ),
        ),
        AppSpacing.gapHorizontalSM,
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
