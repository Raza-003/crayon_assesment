import 'dart:io';

import 'package:crayon_assesment/model/test_drive_model.dart';
import 'package:crayon_assesment/service/location_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import 'preview_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productName;
  final String productDescription;
  final String rating;

  const ProductDetailsScreen({
    super.key,
    required this.productName,
    required this.productDescription,
    required this.rating,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _showDimensions = true;
  final _highlightsKey = GlobalKey();
  final _specificationKey = GlobalKey();

  final LocationService _locationService = LocationService();

  static const Color primaryRed = Color(0xFFE31837);
  static const Color headingColor = Color(0xFF252525);
  static const Color secondaryColor = Color(0xFF777777);
  static const Color borderColor = Color(0xFFE5E5E5);

  DateTime? _selectedDate;
  File? _selectedImage;

  bool _isLoading = false;
  bool _showApplications = false;
  bool _showLorem = false;

  int _selectedTab = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // COMMON HELPERS

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: headingColor,
        ),
      );
  }

  Future<void> _scrollToSection(GlobalKey key) async {
    final targetContext = key.currentContext;
    if (targetContext == null) return;

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }

  String? _validateName(String? value) {
    return value == null || value.trim().isEmpty
        ? 'Please enter your name'
        : null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter phone number';
    }
    return RegExp(r'^[0-9]{10}$').hasMatch(value.trim())
        ? null
        : 'Enter a valid 10-digit number';
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter email';
    }
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())
        ? null
        : 'Enter a valid email';
  }

  // DATE PICKER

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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryRed,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: headingColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      setState(() => _selectedDate = date);
    }
  }

  // IMAGE PICKER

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

      final fileSize = await file.length();

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Image size must be less than 5 MB.');
        return;
      }

      if (!mounted) return;

      setState(() {
        _selectedImage = file;
      });
    } catch (_) {
      _showMessage('Unable to select image. Please try again.');
    }
  }
  // FORM SUBMISSION

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState?.validate() != true) return;

    if (_selectedImage == null) {
      _showMessage('Please attach an image.');
      return;
    }
    if (_selectedDate == null) {
      _showMessage('Please select a preferred date.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final position = await _locationService.getCurrentLocation();

      final data = TestDriveModel(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        date: DateFormat('dd/MM/yyyy').format(_selectedDate!),
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PreviewScreen(data: data)),
      );

      if (!mounted) return;

      _resetForm();
    } catch (e) {
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _resetForm() {
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();

    setState(() {
      _selectedDate = null;
      _selectedImage = null;
    });

    _formKey.currentState?.reset();
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: headingColor,
        ),
      ),
    );
  }

  // HIGHLIGHT CARD
  Widget _highlightCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFB0B0B0), // left: grey
            Color(0xFFE5E5E5), // right: light grey
          ],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 245, 243, 243),
          borderRadius: BorderRadius.circular(14.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: secondaryColor, size: 23),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 11, color: secondaryColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DIMENSION ITEM
  Widget _dimensionItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: secondaryColor, fontSize: 11),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: headingColor,
            ),
          ),
        ],
      ),
    );
  }

  // DIMENSIONS CARD
  Widget _dimensionRow(Widget left, Widget right) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(child: left),
          const VerticalDivider(width: 1, thickness: 1, color: borderColor),
          Expanded(child: right),
        ],
      ),
    );
  }

  Widget _dimensionsGrid() {
    return Column(
      children: [
        _dimensionRow(
          _dimensionItem('Wheelbase', '5000 mm'),
          _dimensionItem('Overall Length', '11000+ mm'),
        ),
        const Divider(height: 1, color: borderColor),
        _dimensionRow(
          _dimensionItem('Overall Width', '2440 - 2490 mm'),
          _dimensionItem('Ground Clearance', '264 mm'),
        ),
        const Divider(height: 1, color: borderColor),
        _dimensionRow(
          _dimensionItem('Loading Span (Body)', '22 ft'),
          const SizedBox.shrink(),
        ),
      ],
    );
  }
  // EXPANDABLE SECTION

  Widget _expandableSection({
    required String title,
    required bool expanded,
    required VoidCallback onTap,
    required Widget content,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 9),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: headingColor,
                      ),
                    ),
                  ),
                  Icon(
                    expanded ? Icons.remove : Icons.add,
                    size: 21,
                    color: headingColor,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
              child: content,
            ),
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }

  // TEXT FORM FIELD

  Widget _formField({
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
              fontSize: 12,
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

  // DATE FIELD

  Widget _dateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Preferred Date',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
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
              border: Border.all(color: Colors.white.withOpacity(0.35)),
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
      ],
    );
  }

  // NEAREST LOCATION

  Widget _locationField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nearest Location',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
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

  // IMAGE FIELD

  Widget _imageField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attach Image',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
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
                    painter: _DashedBorderPainter(color: Colors.white54),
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
      ],
    );
  }
  // BOOKING FORM

  Widget _testDriveForm() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: primaryRed,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: primaryRed.withOpacity(0.16),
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Experience the power and comfort firsthand.',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
            const SizedBox(height: 18),

            _formField(
              label: 'Full Name',
              hint: 'Enter your name',
              controller: _nameController,
              validator: _validateName,
            ),

            _formField(
              label: 'Phone Number',
              hint: 'Enter phone number',
              controller: _phoneController,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: _validatePhone,
            ),

            _formField(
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
                  foregroundColor: primaryRed,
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
                          color: primaryRed,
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
                          Icon(Icons.arrow_forward, size: 17),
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
                  style: TextStyle(color: Colors.white, fontSize: 12),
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

  // PRODUCT BANNER

  Widget _productBanner() {
    return SizedBox(
      height: 300,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'images/truck.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) {
              return Container(
                color: const Color(0xFFE8E8E8),
                child: const Icon(
                  Icons.local_shipping,
                  size: 90,
                  color: Colors.grey,
                ),
              );
            },
          ),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.45),
                  Colors.transparent,
                  Colors.black.withOpacity(0.18),
                ],
              ),
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top - 12,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.chevron_left,
                  size: 26,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top - 6,
            left: 60,
            right: 60,
            child: const Text(
              'Product Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),

          const Positioned(
            right: 16,
            bottom: 35,
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.ios_share_outlined,
                color: headingColor,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PRODUCT TITLE

  Widget _productTitle() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      // color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.productName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.productDescription,
                  style: const TextStyle(fontSize: 16, color: headingColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0xFF00A651),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star, color: Colors.white, size: 12),
              ),
              const SizedBox(width: 5),
              Text(
                widget.rating,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: headingColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  } // PRODUCT TABS

  Widget _productTabs() {
    final tabs = ['Key Highlights', 'Specification', 'E-Brochure', 'Sales pit'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final active = _selectedTab == index;

          return InkWell(
            onTap: () {
              setState(() => _selectedTab = index);

              if (index == 0) {
                _scrollToSection(_highlightsKey);
              } else if (index == 1) {
                _scrollToSection(_specificationKey);
              } else {
                _showMessage('${tabs[index]} information is not available.');
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? primaryRed : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w500 : FontWeight.w700,
                  color: active ? primaryRed : headingColor,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // KEY HIGHLIGHTS

  Widget _keyHighlights() {
    return Container(
      key: _highlightsKey,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Key Highlights'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.5,
            children: [
              _highlightCard(
                Icons.local_gas_station_outlined,
                'Engine',
                '1.5L 3 Cyl Diesel',
              ),
              _highlightCard(Icons.bolt_outlined, 'Max Power', '59 Kw'),
              _highlightCard(Icons.speed_outlined, 'Max Torque', '48 Nm'),
              _highlightCard(
                Icons.settings_outlined,
                'Displacement',
                '1478 cc',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SPECIFICATIONS

  Widget _productSpecifications() {
    return Container(
      key: _specificationKey,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Specification'),
          _expandableSection(
            title: 'Dimensions',
            expanded: _showDimensions,
            onTap: () => setState(() => _showDimensions = !_showDimensions),
            content: _dimensionsGrid(),
          ),
          _expandableSection(
            title: 'Applications',
            expanded: _showApplications,
            onTap: () => setState(() => _showApplications = !_showApplications),
            content: const Text('Applications', style: TextStyle(fontSize: 13)),
          ),
          _expandableSection(
            title: 'Lorem ipsum',
            expanded: _showLorem,
            onTap: () => setState(() => _showLorem = !_showLorem),
            content: const Text('Lorem ipsum', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  // MAIN SCREEN

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: true,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _productBanner(),
              Transform.translate(
                offset: const Offset(
                  0,
                  -20,
                ), // pulls the sheet up over the banner
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _productTitle(),
                      const Divider(color: Color(0xFFEEEEEE), height: 0.5),
                      _productTabs(),
                      _keyHighlights(),
                      _productSpecifications(),
                      _testDriveForm(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color}) : radius = 9;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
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
      oldDelegate.color != color || oldDelegate.radius != radius;
}
