
import 'package:flutter/material.dart';
import '../services/work_order_service.dart';

class WorkOrderApprovalDetailPage extends StatefulWidget {
  final int workOrderId;

  const WorkOrderApprovalDetailPage({
    super.key,
    required this.workOrderId,
  });

  @override
  State<WorkOrderApprovalDetailPage> createState() =>
      _WorkOrderApprovalDetailPageState();
}

class _WorkOrderApprovalDetailPageState
    extends State<WorkOrderApprovalDetailPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);
  static const Color backgroundColor = Color(0xFFF4F7F8);

  bool isLoading = true;
  bool isSubmitting = false;
  String? errorMessage;

  Map<String, dynamic>? workOrder;

  final TextEditingController remarksController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  @override
  void dispose() {
    remarksController.dispose();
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

  String getStatusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING_APPROVAL':
        return 'Menunggu Approval';
      case 'APPROVED':
        return 'Disetujui';
      case 'REJECTED':
        return 'Ditolak';
      case 'COMPLETED':
        return 'Selesai';
      case 'CANCELLED':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'COMPLETED':
        return Colors.blue;
      case 'PENDING_APPROVAL':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Future<void> submitApproval(bool approved) async {
    final remarks = remarksController.text.trim();

    if (!approved && remarks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alasan penolakan wajib diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          approved ? 'Setujui Penugasan?' : 'Tolak Penugasan?',
        ),
        content: Text(
          approved
              ? 'Apakah Anda yakin ingin menyetujui penugasan ini?'
              : 'Apakah Anda yakin ingin menolak penugasan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  approved ? primaryColor : Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(approved ? 'Ya, Setujui' : 'Ya, Tolak'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      if (approved) {
        await WorkOrderService.approveWorkOrder(
          workOrderId: widget.workOrderId,
          remarks: remarks,
        );
      } else {
        await WorkOrderService.rejectWorkOrder(
          workOrderId: widget.workOrderId,
          remarks: remarks,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approved
                ? 'Penugasan berhasil disetujui.'
                : 'Penugasan berhasil ditolak.',
          ),
          backgroundColor: approved ? primaryColor : Colors.red,
        ),
      );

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'Detail Approval Penugasan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 50,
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
      );
    }

    final item = workOrder!;
    final status = item['status']?.toString() ?? '';
    final assignees = item['assignees'] as List? ?? [];
    final approval = item['approval'];

    final canApprove = status.toUpperCase() == 'PENDING_APPROVAL';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATUS
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  color: primaryColor,
                  size: 30,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status Penugasan',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        getStatusLabel(status),
                        style: TextStyle(
                          color: getStatusColor(status),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          sectionTitle('Informasi Penugasan'),

          detailCard([
            detailRow('Judul', item['title']),
            detailRow('Deskripsi', item['description']),
            detailRow('Lokasi', item['location']),
            detailRow('Prioritas', item['priority']),
            detailRow('Waktu Mulai', formatDate(item['start_at'])),
            detailRow('Waktu Selesai', formatDate(item['end_at'])),
          ]),

          const SizedBox(height: 20),

          sectionTitle('Petugas yang Ditugaskan'),

          if (assignees.isEmpty)
            detailCard([
              const Text(
                'Tidak ada data petugas.',
                style: TextStyle(color: Colors.grey),
              ),
            ])
          else
            ...assignees.map((person) {
              final name =
                  person['employee_name']?.toString() ?? '-';
              final code =
                  person['employee_code']?.toString() ?? '-';
              final type =
                  person['employee_type']?.toString() ?? '-';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFE5F2EE),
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
                              fontWeight: FontWeight.bold,
                              color: darkColor,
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
                  ],
                ),
              );
            }),

          if (approval != null) ...[
            const SizedBox(height: 15),
            sectionTitle('Informasi Keputusan'),
            detailCard([
              detailRow(
                'Keputusan',
                approval['decision'],
              ),
              detailRow(
                'Diputuskan oleh',
                approval['approver_name'],
              ),
              detailRow(
                'Catatan',
                approval['remarks'],
              ),
              detailRow(
                'Tanggal keputusan',
                formatDate(approval['decided_at']),
              ),
            ]),
          ],

          if (canApprove) ...[
            const SizedBox(height: 20),

            sectionTitle('Catatan SPV'),

            TextField(
              controller: remarksController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    'Masukkan catatan persetujuan atau alasan penolakan...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isSubmitting
                        ? null
                        : () => submitApproval(false),
                    icon: const Icon(Icons.close),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isSubmitting
                        ? null
                        : () => submitApproval(true),
                    icon: const Icon(Icons.check),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (isSubmitting) ...[
              const SizedBox(height: 15),
              const Center(
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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

  Widget detailCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value?.toString().isNotEmpty == true
                ? value.toString()
                : '-',
            style: const TextStyle(
              fontSize: 14,
              color: darkColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
