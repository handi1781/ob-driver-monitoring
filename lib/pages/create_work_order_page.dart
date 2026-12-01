
import 'package:flutter/material.dart';

import '../services/employee_service.dart';
import '../services/work_order_service.dart';

class CreateWorkOrderPage extends StatefulWidget {
  const CreateWorkOrderPage({super.key});

  @override
  State<CreateWorkOrderPage> createState() =>
      _CreateWorkOrderPageState();
}

class _CreateWorkOrderPageState extends State<CreateWorkOrderPage> {
  static const Color primaryColor = Color(0xFF08745C);
  static const Color darkColor = Color(0xFF173B45);

  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  List<Map<String, dynamic>> employees = [];
  final Set<int> selectedEmployeeIds = {};

  bool isLoadingEmployees = true;
  bool isSubmitting = false;

  String priority = 'NORMAL';

  @override
  void initState() {
    super.initState();
    loadEmployees();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> loadEmployees() async {
    try {
      final data = await EmployeeService.getEmployees();

      if (!mounted) return;

      setState(() {
        employees = data;
        isLoadingEmployees = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingEmployees = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat karyawan: $e')),
      );
    }
  }

  Future<void> submitWorkOrder() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedEmployeeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu OB atau Driver.'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await WorkOrderService.createWorkOrder(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        priority: priority,
        employeeIds: selectedEmployeeIds.toList(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Penugasan berhasil dikirim untuk persetujuan SPV.',
          ),
          backgroundColor: primaryColor,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuat penugasan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: darkColor,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label wajib diisi';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget buildEmployeeList() {
    if (isLoadingEmployees) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(25),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (employees.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(15),
        child: Text('Belum ada OB/Driver aktif.'),
      );
    }

    return Column(
      children: employees.map((employee) {
        final id = int.tryParse(employee['id'].toString());

        if (id == null) return const SizedBox.shrink();

        final isSelected = selectedEmployeeIds.contains(id);

        return CheckboxListTile(
          value: isSelected,
          activeColor: primaryColor,
          contentPadding: EdgeInsets.zero,
          title: Text(
            employee['employee_name']?.toString() ?? '-',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: darkColor,
            ),
          ),
          subtitle: Text(
            '${employee['employee_code'] ?? '-'} • '
            '${employee['employee_type'] ?? '-'}',
          ),
          onChanged: (checked) {
            setState(() {
              if (checked == true) {
                selectedEmployeeIds.add(id);
              } else {
                selectedEmployeeIds.remove(id);
              }
            });
          },
        );
      }).toList(),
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
          'Buat Penugasan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            buildTextField(
              label: 'Judul Penugasan',
              controller: _titleController,
              hint: 'Contoh: Pembersihan area kantor',
            ),

            buildTextField(
              label: 'Instruksi / Detail Pekerjaan',
              controller: _descriptionController,
              hint: 'Jelaskan pekerjaan yang harus dilakukan',
              maxLines: 4,
            ),

            buildTextField(
              label: 'Lokasi Pekerjaan',
              controller: _locationController,
              hint: 'Contoh: Gedung A lantai 2',
            ),

            const Text(
              'Pilih OB / Driver',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: darkColor,
              ),
            ),
            const SizedBox(height: 5),

            Text(
              '${selectedEmployeeIds.length} karyawan dipilih',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: buildEmployeeList(),
            ),

            const SizedBox(height: 22),

            const Text(
              'Jadwal Penugasan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: darkColor,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: primaryColor,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Waktu mulai otomatis tercatat saat penugasan dibuat. '
                      'Waktu selesai otomatis tercatat setelah seluruh OB/Driver '
                      'yang ditugaskan menyelesaikan pekerjaannya.',
                      style: TextStyle(
                        color: darkColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Prioritas',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: darkColor,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: priority,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'LOW',
                  child: Text('Rendah'),
                ),
                DropdownMenuItem(
                  value: 'NORMAL',
                  child: Text('Normal'),
                ),
                DropdownMenuItem(
                  value: 'HIGH',
                  child: Text('Tinggi'),
                ),
                DropdownMenuItem(
                  value: 'URGENT',
                  child: Text('Mendesak'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => priority = value);
                }
              },
            ),

            const SizedBox(height: 28),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isSubmitting ? null : submitWorkOrder,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  isSubmitting
                      ? 'Mengirim...'
                      : 'Kirim untuk Persetujuan SPV',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
