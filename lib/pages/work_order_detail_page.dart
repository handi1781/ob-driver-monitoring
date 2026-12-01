
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/work_order_service.dart';

class WorkOrderDetailPage extends StatefulWidget {
  final int workOrderId;

  const WorkOrderDetailPage({
    super.key,
    required this.workOrderId,
  });

  @override
  State<WorkOrderDetailPage> createState() =>
      _WorkOrderDetailPageState();
}

class _WorkOrderDetailPageState extends State<WorkOrderDetailPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);

  Map<String, dynamic>? workOrder;
  bool isLoading = true;
  bool isSubmitting = false;
  String? errorMessage;

  final TextEditingController completionNoteController =
      TextEditingController();

  final ImagePicker imagePicker = ImagePicker();
  File? completionPhoto;

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  @override
  void dispose() {
    completionNoteController.dispose();
    super.dispose();
  }

  Future<void> loadDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await WorkOrderService.getWorkOrderDetail(
        widget.workOrderId,
      );

      if (!mounted) return;

      setState(() {
        workOrder = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING_APPROVAL':
        return 'Menunggu Persetujuan';
      case 'APPROVED':
        return 'Disetujui';
      case 'REJECTED':
        return 'Ditolak';
      case 'COMPLETED':
        return 'Selesai';
      case 'CANCELLED':
        return 'Dibatalkan';
      case 'ASSIGNED':
        return 'Belum Selesai';
      default:
        return status;
    }
  }

  Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'COMPLETED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      case 'ASSIGNED':
        return Colors.orange;
      default:
        return Colors.orange;
    }
  }

  String priorityLabel(String priority) {
    switch (priority.toUpperCase()) {
      case 'LOW':
        return 'Rendah';
      case 'NORMAL':
        return 'Normal';
      case 'HIGH':
        return 'Tinggi';
      case 'URGENT':
        return 'Mendesak';
      default:
        return priority;
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day-$month-$year $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: darkColor,
        ),
      ),
    );
  }

  Widget infoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: darkColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAssignees(List assignees) {
    if (assignees.isEmpty) {
      return const Text('Belum ada penerima tugas.');
    }

    return Column(
      children: assignees.map((item) {
        final name = item['employee_name']?.toString() ?? '-';
        final code = item['employee_code']?.toString() ?? '-';
        final type = item['employee_type']?.toString() ?? '-';
        final status = item['status']?.toString() ?? '-';

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F7F8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE1F1EC),
                child: Icon(
                  Icons.person,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: darkColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$code • $type',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor(status).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel(status),
                  style: TextStyle(
                    color: statusColor(status),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget buildApproval(Map<String, dynamic>? approval) {
    if (approval == null) {
      return const Text(
        'Belum ada keputusan dari SPV.',
        style: TextStyle(color: Colors.grey),
      );
    }

    final decision = approval['decision']?.toString() ?? '-';
    final remarks = approval['remarks']?.toString() ?? '';
    final approver = approval['approver_name']?.toString() ?? '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: statusColor(decision).withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor(decision).withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            decision == 'APPROVED'
                ? 'Penugasan Disetujui'
                : decision == 'REJECTED'
                    ? 'Penugasan Ditolak'
                    : decision,
            style: TextStyle(
              color: statusColor(decision),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          infoRow(
            Icons.person_outline,
            'Diputuskan oleh',
            approver,
          ),
          if (remarks.isNotEmpty)
            infoRow(
              Icons.comment_outlined,
              'Catatan SPV',
              remarks,
            ),
          if (remarks.isEmpty)
            const Text(
              'Tidak ada catatan dari SPV.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  // =========================================================
  // CEK WAKTU MULAI PENUGASAN
  // =========================================================

  bool isStartTimeReached(dynamic value) {
    if (value == null) return false;

    try {
      final startAt = DateTime.parse(value.toString()).toLocal();
      return !DateTime.now().isBefore(startAt);
    } catch (_) {
      return false;
    }
  }

  // =========================================================
  // PILIH FOTO BUKTI PEKERJAAN
  // =========================================================

  Future<void> pickCompletionPhoto(ImageSource source) async {
    if (isSubmitting) return;

    try {
      final XFile? pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (pickedFile == null) return;

      if (!mounted) return;

      setState(() {
        completionPhoto = File(pickedFile.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void removeCompletionPhoto() {
    setState(() {
      completionPhoto = null;
    });
  }

  Widget buildPhotoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto Bukti Pekerjaan *',
          style: TextStyle(
            color: darkColor,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Wajib melampirkan foto sebagai bukti bahwa pekerjaan sudah selesai.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),

        if (completionPhoto != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              completionPhoto!,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () => pickCompletionPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Foto Ulang'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: isSubmitting ? null : removeCompletionPhoto,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                tooltip: 'Hapus foto',
              ),
            ],
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () => pickCompletionPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Ambil Foto'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () => pickCompletionPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7F8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 38,
                  color: Colors.grey,
                ),
                SizedBox(height: 8),
                Text(
                  'Belum ada foto bukti',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // =========================================================
  // SELESAIKAN PENUGASAN
  // =========================================================

  Future<void> completeAssignment() async {
    if (isSubmitting) return;

    if (completionPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan ambil atau pilih foto bukti pekerjaan terlebih dahulu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Selesaikan Penugasan?'),
          content: const Text(
            'Apakah pekerjaan ini benar-benar sudah selesai? Foto bukti akan dikirim bersama laporan penyelesaian.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Ya, Selesaikan'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      await WorkOrderService.completeWorkOrder(
        workOrderId: widget.workOrderId,
        photo: completionPhoto!,
        completionNote: completionNoteController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Penugasan berhasil diselesaikan.'),
          backgroundColor: primaryColor,
        ),
      );

      await loadDetail();

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // =========================================================
  // KONTEN DETAIL
  // =========================================================

  Widget buildContent() {
    final item = workOrder!;

    final status = item['status']?.toString() ?? '-';
    final priority = item['priority']?.toString() ?? 'NORMAL';

    final List assignees = item['assignees'] is List
        ? item['assignees'] as List
        : [];

    final approval = item['approval'] is Map
        ? Map<String, dynamic>.from(item['approval'])
        : null;

    final bool hasAssigned = assignees.any(
      (person) =>
          person['status']?.toString().toUpperCase() == 'ASSIGNED',
    );

    final bool canComplete =
        status.toUpperCase() == 'APPROVED' &&
        hasAssigned &&
        isStartTimeReached(item['start_at']);

    final bool waitingStart =
        status.toUpperCase() == 'APPROVED' &&
        hasAssigned &&
        !isStartTimeReached(item['start_at']);

    return RefreshIndicator(
      onRefresh: loadDetail,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'STATUS PENUGASAN',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  statusLabel(status),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item['title']?.toString() ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          sectionTitle('Informasi Pekerjaan'),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                infoRow(
                  Icons.assignment_outlined,
                  'Judul Penugasan',
                  item['title']?.toString() ?? '-',
                ),
                infoRow(
                  Icons.description_outlined,
                  'Instruksi Pekerjaan',
                  item['description']?.toString() ?? '-',
                ),
                infoRow(
                  Icons.location_on_outlined,
                  'Lokasi',
                  item['location']?.toString() ?? '-',
                ),
                infoRow(
                  Icons.flag_outlined,
                  'Prioritas',
                  priorityLabel(priority),
                ),
                infoRow(
                  Icons.calendar_month_outlined,
                  'Mulai',
                  formatDate(item['start_at']),
                ),
                infoRow(
                  Icons.event_outlined,
                  'Selesai',
                  formatDate(item['end_at']),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          sectionTitle('OB / Driver yang Ditugaskan'),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: buildAssignees(assignees),
          ),

          const SizedBox(height: 22),

          sectionTitle('Persetujuan SPV'),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: buildApproval(approval),
          ),

          // FORM PENYELESAIAN

          if (canComplete) ...[
            const SizedBox(height: 22),

            sectionTitle('Penyelesaian Pekerjaan'),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildPhotoPicker(),

                  const SizedBox(height: 22),

                  const Text(
                    'Catatan Penyelesaian (Opsional)',
                    style: TextStyle(
                      color: darkColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: completionNoteController,
                    maxLines: 4,
                    enabled: !isSubmitting,
                    decoration: InputDecoration(
                      hintText:
                          'Tuliskan keterangan pekerjaan yang sudah dilakukan...',
                      filled: true,
                      fillColor: const Color(0xFFF4F7F8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : completeAssignment,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        isSubmitting
                            ? 'Mengirim...'
                            : 'Selesaikan Penugasan',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (waitingStart) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: Colors.orange,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tombol penyelesaian akan tersedia setelah waktu mulai penugasan.',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F8),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Detail Penugasan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadDetail,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 45,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: loadDetail,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : workOrder == null
                  ? const Center(
                      child: Text('Data penugasan tidak ditemukan.'),
                    )
                  : buildContent(),
    );
  }
}
