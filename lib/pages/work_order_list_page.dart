
import 'package:flutter/material.dart';

import '../services/work_order_service.dart';
import 'work_order_detail_page.dart';

class WorkOrderListPage extends StatefulWidget {
  const WorkOrderListPage({super.key});

  @override
  State<WorkOrderListPage> createState() => _WorkOrderListPageState();
}

class _WorkOrderListPageState extends State<WorkOrderListPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);

  List<Map<String, dynamic>> workOrders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadWorkOrders();
  }

  Future<void> loadWorkOrders() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await WorkOrderService.getMyWorkOrders();

      if (!mounted) return;

      setState(() {
        workOrders = data;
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

    final text = value.toString();

    if (text.length < 16) return text;

    return text.substring(0, 16);
  }

  String statusLabel(String status) {
    switch (status) {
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
      default:
        return status;
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'APPROVED':
        return Colors.green;
      case 'COMPLETED':
        return Colors.teal;
      case 'REJECTED':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String priorityLabel(String priority) {
    switch (priority) {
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

  Widget buildWorkOrderCard(Map<String, dynamic> item) {
    final status = item['status']?.toString() ?? '-';
    final priority = item['priority']?.toString() ?? 'NORMAL';

    final id = int.tryParse(item['id'].toString());

    final total = int.tryParse(
          item['total_assignees']?.toString() ?? '0',
        ) ??
        0;

    final completed = int.tryParse(
          item['completed_assignees']?.toString() ?? '0',
        ) ??
        0;

    final progress = total > 0 ? completed / total : 0.0;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (id == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ID penugasan tidak valid.'),
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkOrderDetailPage(
              workOrderId: id,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item['title']?.toString() ?? '-',
                    style: const TextStyle(
                      color: darkColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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

            const SizedBox(height: 13),

            _buildInfo(
              Icons.location_on_outlined,
              item['location']?.toString() ?? '-',
            ),

            const SizedBox(height: 8),

            _buildInfo(
              Icons.calendar_month_outlined,
              '${formatDate(item['start_at'])} sampai '
              '${formatDate(item['end_at'])}',
            ),

            const SizedBox(height: 8),

            _buildInfo(
              Icons.flag_outlined,
              'Prioritas: ${priorityLabel(priority)}',
            ),

            const SizedBox(height: 15),

            if (status == 'APPROVED' || status == 'COMPLETED') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Progres penyelesaian',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: darkColor,
                    ),
                  ),
                  Text(
                    '$completed dari $total selesai',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 12),
            ],

            if (item['description'] != null &&
                item['description'].toString().isNotEmpty) ...[
              const Divider(),
              const Text(
                'Instruksi pekerjaan',
                style: TextStyle(
                  color: darkColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item['description'].toString(),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 17, color: primaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ),
      ],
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
          'Daftar Penugasan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadWorkOrders,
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
                    padding: const EdgeInsets.all(25),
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
                        ElevatedButton.icon(
                          onPressed: loadWorkOrders,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : workOrders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 65,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada penugasan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: darkColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Penugasan yang dibuat akan muncul di sini.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadWorkOrders,
                      child: ListView(
                        padding: const EdgeInsets.all(17),
                        children: [
                          Text(
                            '${workOrders.length} Penugasan',
                            style: const TextStyle(
                              color: darkColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 15),
                          ...workOrders.map(buildWorkOrderCard),
                        ],
                      ),
                    ),
    );
  }
}
