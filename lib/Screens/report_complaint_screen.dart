import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_footer.dart';
import '../core/app_language.dart';
import '../core/common_app_bar.dart';
import '../providers/complaint_provider.dart';
import '../core/app_language.dart';

class ReportComplaintScreen extends StatefulWidget {
  const ReportComplaintScreen({super.key});

  @override
  State<ReportComplaintScreen> createState() => _ReportComplaintScreenState();
}

class _ReportComplaintScreenState extends State<ReportComplaintScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _accountController     = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController     = TextEditingController();

  String? _selectedType;

  XFile? _pickedXFile;
  File?  _pickedImage;

  final List<String> _complaintTypeKeys = const [
    'complaint_type_no_electricity',        // এলাকায় বিদ্যুৎ নেই
    'complaint_type_broken_meter_wire',     // মিটারের তার ছেড়া
    'complaint_type_intermittent_power',    // বিদ্যুৎ আসা যাওয়া করে
    'complaint_type_transformer_noise',     // ট্রান্সফরমারে শব্দ হয়ে বিদ্যুৎ নেই
    'complaint_type_tree_on_mainline',      // মেইন লাইনের উপর বাঁশ/গাছ পড়েছে
    'complaint_type_broken_burnt_meter',    // মিটার ভাঙ্গা/পুড়া
    'complaint_type_low_voltage',           // ভোল্টেজ কম
    'complaint_type_high_voltage',          // ভোল্টেজ বেশি
    'complaint_type_phase_missing',         // ১ফেজ/২ফেজ এ বিদ্যুৎ নেই
    'complaint_type_electrified_house',     // ঘর বিদ্যুতায়িত হয়ে গিয়েছে
    'complaint_type_fire',                  // আগুন লেগেছে
    'complaint_type_broken_pole',           // পোল/খুঁটি ভেঙ্গে গিয়েছে
    'complaint_type_leaning_pole',          // পোল হেলে গিয়েছে
  ];

  @override
  void dispose() {
    _accountController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 70);

    if (pickedFile != null) {
      setState(() {
        _pickedXFile = pickedFile;
        if (!kIsWeb) {
          _pickedImage = File(pickedFile.path);
        }
      });
    }
  }

  void _removeImage() {
    setState(() {
      _pickedXFile = null;
      _pickedImage = null;
    });
  }

  Widget _buildImagePreview() {
    if (_pickedXFile == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_a_photo_outlined, size: 36, color: Colors.grey),
          const SizedBox(height: 8),
          Text(
            AppStrings.get('tap_to_add_image'),
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          kIsWeb
              ? Image.network(
            _pickedXFile!.path,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
            ),
          )
              : Image.file(
            _pickedImage!,
            fit: BoxFit.cover,
          ),
          Positioned(
            top: 6,
            right: 6,
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.black54,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.close, size: 16, color: Colors.white),
                onPressed: _removeImage,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              if (!kIsWeb)
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: Text(AppStrings.get('take_photo')),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(AppStrings.get('choose_from_gallery')),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_pickedXFile != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: Text(
                    AppStrings.get('remove_image'),
                    style: const TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    _removeImage();
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.get('err_complaint_type_required'))),
      );
      return;
    }

    final success = await context.read<ComplaintProvider>().submitComplaint(
      accountNumber: _accountController.text.trim(),
      complaintType: _selectedType!,
      description: _descriptionController.text.trim(),
      address: _addressController.text.trim(),
      imageFile: kIsWeb ? null : _pickedImage,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('complaint_submitted_success')),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('complaint_submit_failed')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: CommonAppBar(title: AppStrings.get('report_complaint_title')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Account Number
                  TextFormField(
                    controller: _accountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppStrings.get('account_number'),
                      prefixIcon: const Icon(Icons.numbers),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.get('err_account_number_required');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Complaint Type Dropdown
                  // *** FIX: isExpanded: true যোগ করা হয়েছে যাতে dropdown তার
                  // available width এর মধ্যেই থাকে, এবং item এর Text কে
                  // overflow: ellipsis সহ wrap করা হয়েছে যাতে লম্বা টেক্সট
                  // (যেমন "ট্রান্সফরমারে শব্দ হয়ে বিদ্যুৎ নেই") 34px overflow না করে ***
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: AppStrings.get('complaint_type'),
                      prefixIcon: const Icon(Icons.report_problem_outlined),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    items: _complaintTypeKeys
                        .map((key) => DropdownMenuItem(
                      value: key,
                      child: Text(
                        AppStrings.get(key),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ))
                        .toList(),
                    selectedItemBuilder: (context) {
                      return _complaintTypeKeys.map((key) {
                        return Text(
                          AppStrings.get(key),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: Colors.black87,
                          ),
                        );
                      }).toList();
                    },
                    onChanged: (value) => setState(() => _selectedType = value),
                  ),
                  const SizedBox(height: 14),

                  // Address
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppStrings.get('address'),
                      prefixIcon: const Icon(Icons.location_on_outlined),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.get('err_address_required');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: AppStrings.get('detailed_description'),
                      alignLabelWithHint: true,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(bottom: 60),
                        child: Icon(Icons.description_outlined),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.get('err_description_required');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Image Upload Section
                  Text(
                    AppStrings.get('add_image_optional'),
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: _showImageSourceSheet,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: _buildImagePreview(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  Consumer<ComplaintProvider>(
                    builder: (context, provider, _) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3D5CFF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed:
                        provider.isSubmitting ? null : _submitComplaint,
                        child: provider.isSubmitting
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                            : Text(
                          AppStrings.get('submit'),
                          style: const TextStyle(fontSize: 15),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const AppFooter(),
        );
      },
    );
  }
}