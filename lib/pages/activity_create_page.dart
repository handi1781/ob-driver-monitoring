
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/activity_service.dart';
import '../services/jobdesk_service.dart';

class ActivityCreatePage extends StatefulWidget {
  final String role;

  const ActivityCreatePage({
    super.key,
    required this.role,
  });

  @override
  State<ActivityCreatePage> createState() =>
      _ActivityCreatePageState();
}

class _ActivityCreatePageState extends State<ActivityCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _descriptionController =
      TextEditingController();

  static const Color primaryColor = Color(0xFF08745C);

  List<dynamic> _jobdesks = [];
  final List<XFile> _photos = [];

  int? _selectedJobdeskId;

  bool _isLoading = true;
  bool _isSubmitting = false;

  DateTime _selectedDate = DateTime.now();

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  @override
  void initState() {
    super.initState();
    _loadJobdesks();
  }

  // =========================================================
  // LOAD JOBDESK
  // =========================================================

  Future<void> _loadJobdesks() async {
    try {
      final data = await JobdeskService.getJobdesks(
        employeeType: widget.role,
      );

      if (!mounted) return;

      setState(() {
        _jobdesks = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Gagal memuat Jobdesk: $e');
    }
  }

  // =========================================================
  // PILIH FOTO
  // =========================================================

  Future<void> _pickPhotos(ImageSource source) async {
    if (_isSubmitting) return;

    try {
      final remaining = 5 - _photos.length;

      if (remaining <= 0) {
        _showMessage('Maksimal 5 foto aktivitas.');
        return;
      }

      if (source == ImageSource.camera) {
        final photo = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );

        if (photo == null || !mounted) return;

        setState(() {
          _photos.add(photo);
        });
      } else {
        final selected = await _imagePicker.pickMultiImage(
          imageQuality: 85,
          limit: remaining,
        );

        if (selected.isEmpty || !mounted) return;

        setState(() {
          _photos.addAll(selected.take(remaining));
        });
      }
    } catch (e) {
      _showMessage('Gagal memilih foto: $e');
    }
  }

  // =========================================================
  // PILIH SUMBER FOTO
  // =========================================================

  void _showPhotoOptions() {
    if (_isSubmitting) return;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil Foto dengan Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotos(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhotos(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // HAPUS FOTO
  // =========================================================

  void _removePhoto(int index) {
    if (_isSubmitting) return;

    setState(() {
      _photos.removeAt(index);
    });
  }

  // =========================================================
  // PESAN
  // =========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // =========================================================
  // FORMAT TANGGAL
  // =========================================================

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$day-$month-$year';
  }

  // =========================================================
  // FORMAT JAM
  // =========================================================

  String _formatTime(TimeOfDay? time) {
    if (time == null) {
      return 'Pilih jam';
    }

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  // =========================================================
  // FORMAT DATETIME UNTUK BACKEND
  // =========================================================

  String _dateTimeString(TimeOfDay time) {
    final year = _selectedDate.year.toString().padLeft(4, '0');
    final month = _selectedDate.month.toString().padLeft(2, '0');
    final day = _selectedDate.day.toString().padLeft(2, '0');

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$year-$month-$day $hour:$minute:00';
  }

  // =========================================================
  // PILIH TANGGAL
  // =========================================================

  Future<void> _pickDate() async {
    if (_isSubmitting) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // =========================================================
  // PILIH JAM
  // =========================================================

  Future<void> _pickTime({
    required bool isStart,
  }) async {
    if (_isSubmitting) return;

    final picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? TimeOfDay.now())
          : (_endTime ?? TimeOfDay.now()),
    );

    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  // =========================================================
  // SIMPAN AKTIVITAS
  // =========================================================

  Future<void> _submitActivity() async {
    if (_isSubmitting) return;

    // Validasi Jobdesk dan form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validasi jam
    if (_startTime == null || _endTime == null) {
      _showMessage(
        'Jam mulai dan selesai wajib diisi.',
      );
      return;
    }

    // Validasi urutan jam
    final startMinutes =
        _startTime!.hour * 60 + _startTime!.minute;

    final endMinutes =
        _endTime!.hour * 60 + _endTime!.minute;

    if (endMinutes <= startMinutes) {
      _showMessage(
        'Jam selesai harus lebih besar dari jam mulai.',
      );
      return;
    }

    // Validasi foto
    if (_photos.isEmpty) {
      _showMessage(
        'Minimal pilih 1 foto aktivitas.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final result = await ActivityService.createActivity(
        jobdeskId: _selectedJobdeskId!,
        startAt: _dateTimeString(_startTime!),
        endAt: _dateTimeString(_endTime!),
        description: _descriptionController.text.trim(),
        photoPaths: _photos
            .map((photo) => photo.path)
            .toList(),
      );

      if (!mounted) return;

      final message = result['message']?.toString() ??
          'Aktivitas berhasil disimpan.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: primaryColor,
        ),
      );

      // Kembali ke halaman sebelumnya setelah berhasil
      Navigator.pop(context, true);
    } catch (e) {
      _showMessage(
        'Gagal menyimpan aktivitas: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  // =========================================================
  // TAMPILAN
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Aktivitas'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _jobdesks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.work_off_outlined,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada Jobdesk aktif untuk ${widget.role}.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _isLoading = true;
                            });
                            _loadJobdesks();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // JUDUL
                      Text(
                        'Aktivitas ${widget.role}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // JOBDESK
                      const Text(
                        'Jobdesk',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      DropdownButtonFormField<int>(
                        value: _selectedJobdeskId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Pilih Jobdesk',
                        ),
                        items: _jobdesks.map((item) {
                          return DropdownMenuItem<int>(
                            value: int.parse(
                              item['id'].toString(),
                            ),
                            child: Text(
                              item['jobdesk_name'].toString(),
                            ),
                          );
                        }).toList(),
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedJobdeskId = value;
                                });
                              },
                        validator: (value) {
                          if (value == null) {
                            return 'Jobdesk wajib dipilih';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // TANGGAL
                      const Text(
                        'Tanggal Aktivitas',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      OutlinedButton.icon(
                        onPressed:
                            _isSubmitting ? null : _pickDate,
                        icon: const Icon(
                          Icons.calendar_month,
                        ),
                        label: Text(
                          _formatDate(_selectedDate),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // JAM MULAI
                      const Text(
                        'Jam Mulai',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      OutlinedButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : () => _pickTime(isStart: true),
                        icon: const Icon(
                          Icons.access_time,
                        ),
                        label: Text(
                          _formatTime(_startTime),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // JAM SELESAI
                      const Text(
                        'Jam Selesai',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      OutlinedButton.icon(
                        onPressed: _isSubmitting
                            ? null
                            : () => _pickTime(isStart: false),
                        icon: const Icon(
                          Icons.access_time,
                        ),
                        label: Text(
                          _formatTime(_endTime),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // DESKRIPSI
                      const Text(
                        'Deskripsi Aktivitas',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        enabled: !_isSubmitting,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText:
                              'Tuliskan detail aktivitas...',
                        ),
                      ),

                      const SizedBox(height: 24),

                      // FOTO
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Foto Aktivitas',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${_photos.length}/5 foto',
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      OutlinedButton.icon(
                        onPressed:
                            _photos.length >= 5 || _isSubmitting
                                ? null
                                : _showPhotoOptions,
                        icon: const Icon(
                          Icons.add_a_photo,
                        ),
                        label: const Text(
                          'Tambah Foto',
                        ),
                      ),

                      // PREVIEW FOTO
                      if (_photos.isNotEmpty) ...[
                        const SizedBox(height: 12),

                        GridView.builder(
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: _photos.length,
                          itemBuilder: (context, index) {
                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  child: Image.file(
                                    File(_photos[index].path),
                                    fit: BoxFit.cover,
                                  ),
                                ),

                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: InkWell(
                                    onTap: _isSubmitting
                                        ? null
                                        : () => _removePhoto(index),
                                    child: Container(
                                      padding:
                                          const EdgeInsets.all(4),
                                      decoration:
                                          const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],

                      const SizedBox(height: 28),

                      // TOMBOL SIMPAN
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryColor,
                          minimumSize: const Size(
                            double.infinity,
                            50,
                          ),
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : _submitActivity,
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Simpan Aktivitas',
                              ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
