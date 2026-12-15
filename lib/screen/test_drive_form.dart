// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:crayon_assesment/global/colors.dart';
import 'package:crayon_assesment/model/test_drive_model.dart';
import 'package:crayon_assesment/screen/preview_screen.dart';
import 'package:crayon_assesment/service/location_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class TestDriveForm extends StatefulWidget {
  const TestDriveForm({super.key});

  @override
  State<TestDriveForm> createState() => _TestDriveFormState();
}

class _TestDriveFormState extends State<TestDriveForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  final _locationService = LocationService();

  DateTime? _selectedDate;
  File? _selectedImage;
  bool _isLoading = false;
  bool _showErrors = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) =>
      value == null || value.trim().isEmpty ? 'Please enter your name' : null;

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter phone number';
    }
    return RegExp(r'^[0-9]{10}$').hasMatch(value.trim())
        ? null
        : 'Enter a valid 10-digit number';
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter email';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())
        ? null
        : 'Enter a valid email';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.headingColor,
        ),
      );
  }

  Future<void> _selectDate() async {
    final tomorrow = DateUtils.dateOnly(DateTime.now())
        .add(const Duration(days: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      selectableDayPredicate: (day) =>
          day.weekday != DateTime.saturday && day.weekday != DateTime.sunday,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primaryRed,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: AppColors.headingColor,
          ),
        ),
        child: child!,
      ),
    );

    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return;

      final extension = image.path.split('.').last.toLowerCase();
      if (!['jpg', 'jpeg', 'png'].contains(extension)) {
        _showMessage('Please select a JPG or PNG image.');
        return;
      }

      final file = File(image.path);
      if (!await file.exists()) {
        _showMessage('Selected image could not be found.');
        return;
      }
      if (await file.length() > 5 * 1024 * 1024) {
        _showMessage('Image size must be less than 5 MB.');
        return;
      }

      if (mounted) setState(() => _selectedImage = file);
    } catch (_) {
      _showMessage('Unable to select image. Please try again.');
    }
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();
    setState(() => _showErrors = true);

    if (_formKey.currentState?.validate() != true ||
        _selectedDate == null ||
        _selectedImage == null) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final position = await _locationService.getCurrentLocation();
      if (!mounted) return;

      final data = TestDriveModel(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        date: DateFormat('dd/MM/yyyy').format(_selectedDate!),
        latitude: position.latitude,
        longitude: position.longitude,
      );

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PreviewScreen(data: data)),
      );

      if (mounted) _resetForm();
    } catch (e) {
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _phoneController.clear();
    _emailController.clear();
    setState(() {
      _selectedDate = null;
      _selectedImage = null;
      _showErrors = false;
    });
  }

  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            style: const TextStyle(fontSize: 13, color: Colors.white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white70, fontSize: 13),
              prefixIcon: icon == null
                  ? null
                  : Icon(icon, color: Colors.white70, size: 18),
              filled: true,
              fillColor: Colors.white.withOpacity(0.10),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Colors.white, width: 1.3),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Colors.white),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Colors.white),
              ),
              errorStyle: const TextStyle(color: Colors.white, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldError(String? message) {
    if (!_showErrors || message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 5, left: 4),
      child: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
    );
  }

  Widget _dateField() {
    final error = _showErrors && _selectedDate == null
        ? 'Please select preferred date'
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Preferred Date',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: _selectDate,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: error == null ? Colors.transparent : Colors.white,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: Colors.white70,
                ),
                const SizedBox(width: 12),
                Text(
                  _selectedDate == null
                      ? 'DD/MM/YYYY'
                      : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        _fieldError(error),
      ],
    );
  }

  Widget _imageField() {
    final error = _showErrors && _selectedImage == null
        ? 'Please attach an image'
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attach Image',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 7),
        InkWell(
          onTap: _pickImage,
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            width: double.infinity,
            height: 82,
            child: _selectedImage == null
                ? CustomPaint(
                    painter: _DashedBorderPainter(
                      color: error == null ? Colors.white54 : Colors.white,
                    ),
                    child: const Center(
                      child: Icon(Icons.add, color: Colors.white70, size: 24),
                    ),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(_selectedImage!, fit: BoxFit.cover),
                        Positioned(
                          top: 5,
                          right: 5,
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.black54,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: () =>
                                  setState(() => _selectedImage = null),
                              icon: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        _fieldError(error),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppColors.primaryRed,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryRed.withOpacity(0.16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Book a Test Drive',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Experience the power and comfort firsthand.',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 18),
            _textField(
              label: 'Full Name',
              hint: 'Enter your name',
              controller: _nameController,
              validator: _validateName,
            ),
            _textField(
              label: 'Phone Number',
              hint: 'Enter phone number',
              controller: _phoneController,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: _validatePhone,
            ),
            _textField(
              label: 'Email',
              hint: 'Enter email address',
              controller: _emailController,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            _dateField(),
            const SizedBox(height: 14),
            _locationField(),
            const SizedBox(height: 14),
            _imageField(),
            const SizedBox(height: 19),
            SizedBox(
              width: double.infinity,
              height: 47,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryRed,
                  disabledBackgroundColor: Colors.white70,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 21,
                        width: 21,
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Schedule Test Drive',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 9),
                          Icon(Icons.arrow_forward_ios, size: 17),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.white30),
            const SizedBox(height: 5),
            const Center(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(color: Colors.white, fontSize: 15),
                  children: [
                    TextSpan(text: 'Or call us at '),
                    TextSpan(
                      text: '1800-XXX-XXXX',
                      style: TextStyle(fontWeight: FontWeight.bold),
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

  Widget _locationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nearest Location',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.transparent),
          ),
          child: const Row(
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: Colors.white70),
              SizedBox(width: 12),
              Text(
                'Mumbai',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(9)),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
