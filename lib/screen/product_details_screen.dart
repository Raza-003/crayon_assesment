// ignore_for_file: deprecated_member_use

import 'package:crayon_assesment/global/colors.dart';
import 'package:crayon_assesment/widgets/test_drive_form.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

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
  bool _showDimensions = true;
  final _highlightsKey = GlobalKey();
  final _specificationKey = GlobalKey();

  bool _showApplications = false;
  bool _showLorem = false;

  int _selectedTab = 0;

  void _showMessage(String message) {
    if (!mounted) return;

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

  Future<void> _shareProduct() async {
    final text =
        '''
Check out this vehicle!

Vehicle: ${widget.productName}

Description: ${widget.productDescription}

Rating: ${widget.rating}/5

Explore more details and book your test drive!
''';

    await SharePlus.instance.share(
      ShareParams(text: text, subject: widget.productName),
    );
  }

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
              SizedBox(
                height: 300,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'images/truck.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (_, _, _) {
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

                    Positioned(
                      right: 16,
                      bottom: 35,
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: _shareProduct,
                          icon: const Icon(
                            Icons.ios_share_outlined,
                            color: AppColors.headingColor,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                      const TestDriveForm(),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Color(0xfff8f8f8),
          borderRadius: BorderRadius.circular(14.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.secondaryColor, size: 23),
                const SizedBox(width: 5),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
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
            style: const TextStyle(
              color: AppColors.secondaryColor,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.headingColor,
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
          const VerticalDivider(
            width: 1,
            thickness: 1,
            color: AppColors.borderColor,
          ),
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
        const Divider(height: 1, color: AppColors.borderColor),
        _dimensionRow(
          _dimensionItem('Overall Width', '2440 - 2490 mm'),
          _dimensionItem('Ground Clearance', '264 mm'),
        ),
        const Divider(height: 1, color: AppColors.borderColor),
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
        border: Border.all(color: AppColors.borderColor),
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: expanded ? AppColors.headingColor : Colors.black,
                      ),
                    ),
                  ),
                  Icon(
                    expanded ? Icons.remove : Icons.add,
                    size: 21,
                    color: AppColors.headingColor,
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
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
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
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.productDescription,
                  style: const TextStyle(fontSize: 16, color: Colors.black),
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
                  color: Colors.lightGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 5),
              Text(
                widget.rating,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.headingColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _productTabs() {
    final tabs = ['Key Highlights', 'Specification', 'E-Brochure', 'Sales pit'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(tabs.length, (index) {
          final active = _selectedTab == index;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: InkWell(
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
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: active ? AppColors.primaryRed : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: active ? FontWeight.w500 : FontWeight.w700,
                    color: active
                        ? AppColors.primaryRed
                        : AppColors.headingColor,
                  ),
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
      padding: const EdgeInsets.fromLTRB(22, 15, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Text(
              'Key Highlights',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.headingColor,
              ),
            ),
          ),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 12,
            childAspectRatio: 2.3,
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
      padding: const EdgeInsets.fromLTRB(22, 15, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Specification',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
          ),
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
}
