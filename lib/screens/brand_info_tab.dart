import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/brand_info.dart';

class BrandInfoTab extends StatefulWidget {
  const BrandInfoTab({super.key});

  @override
  State<BrandInfoTab> createState() => _BrandInfoTabState();
}

class _BrandInfoTabState extends State<BrandInfoTab> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _brandName = TextEditingController();
  final TextEditingController _brandReg = TextEditingController();
  final TextEditingController _brandLocation = TextEditingController();
  final TextEditingController _brandExpiration = TextEditingController();

  final TextEditingController _ranchName = TextEditingController();
  final TextEditingController _ownerName = TextEditingController();
  final TextEditingController _mailingAddress = TextEditingController();
  final TextEditingController _ranchAddress = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _state = TextEditingController();
  final TextEditingController _zip = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  String? _brandImagePath;

  List<BrandInfo> _brands = [];
  BrandInfo? _selectedBrand;

  bool _loading = true;

  // State abbreviations
  final List<String> _states = [
    "AL",
    "AK",
    "AZ",
    "AR",
    "CA",
    "CO",
    "CT",
    "DE",
    "FL",
    "GA",
    "HI",
    "ID",
    "IL",
    "IN",
    "IA",
    "KS",
    "KY",
    "LA",
    "ME",
    "MD",
    "MA",
    "MI",
    "MN",
    "MS",
    "MO",
    "MT",
    "NE",
    "NV",
    "NH",
    "NJ",
    "NM",
    "NY",
    "NC",
    "ND",
    "OH",
    "OK",
    "OR",
    "PA",
    "RI",
    "SC",
    "SD",
    "TN",
    "TX",
    "UT",
    "VT",
    "VA",
    "WA",
    "WV",
    "WI",
    "WY",
  ];

  @override
  void initState() {
    super.initState();
    _loadBrands();
  }

  @override
  void dispose() {
    _brandName.dispose();
    _brandReg.dispose();
    _brandLocation.dispose();
    _brandExpiration.dispose();

    _ranchName.dispose();
    _ownerName.dispose();
    _mailingAddress.dispose();
    _ranchAddress.dispose();
    _city.dispose();
    _state.dispose();
    _zip.dispose();
    _phone.dispose();
    _email.dispose();
    _notes.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // IMAGE RESIZER
  // ------------------------------------------------------------
 
 Future<File> resizeImage(File file) async {
  return await compute(_resizeImageWorker, file);
}
 
  File _resizeImageWorker(File file) {
  try {
    final bytes = file.readAsBytesSync();
    final original = img.decodeImage(bytes);

    // If decode fails (HEIC, corrupted, unsupported), return original file
    if (original == null) return file;

    final resized = img.copyResize(original, width: 1200);
    final resizedBytes = img.encodePng(resized);

    final newFile = File(
      file.path
          .replaceAll(".jpg", "_resized.png")
          .replaceAll(".jpeg", "_resized.png")
          .replaceAll(".heic", "_resized.png"),
    );

    newFile.writeAsBytesSync(resizedBytes);
    return newFile;
  } catch (_) {
    // Fallback: return original file instead of crashing the engine
    return file;
  }
}
  // ------------------------------------------------------------
  // LOAD BRANDS
  // ------------------------------------------------------------
  Future<void> _loadBrands() async {
    final db = DatabaseHelper.instance;
    final brands = await db.getAllBrands();

    setState(() {
      _brands = brands;
      _loading = false;
    });
  }

  // ------------------------------------------------------------
  // SELECT BRAND
  // ------------------------------------------------------------
  void _selectBrand(BrandInfo brand) {
    setState(() {
      _selectedBrand = brand;

      _brandName.text = brand.brandName ?? "";
      _brandReg.text = brand.brandRegistration ?? "";
      _brandLocation.text = brand.brandLocation ?? "";
      _brandExpiration.text = brand.brandExpiration ?? "";

      _ranchName.text = brand.ranchName ?? "";
      _ownerName.text = brand.ownerName ?? "";
      _mailingAddress.text = brand.mailingAddress ?? "";
      _ranchAddress.text = brand.ranchAddress ?? "";
      _city.text = brand.city ?? "";
      _state.text = brand.state ?? "";
      _zip.text = brand.zip ?? "";
      _phone.text = brand.phone ?? "";
      _email.text = brand.email ?? "";
      _notes.text = brand.notes ?? "";

      _brandImagePath = brand.brandImagePath;
    });
  }

  // ------------------------------------------------------------
  // CLEAR FORM
  // ------------------------------------------------------------
  void _createNewBrand() {
    setState(() {
      _selectedBrand = null;

      _brandName.clear();
      _brandReg.clear();
      _brandLocation.clear();
      _brandExpiration.clear();

      _ranchName.clear();
      _ownerName.clear();
      _mailingAddress.clear();
      _ranchAddress.clear();
      _city.clear();
      _state.clear();
      _zip.clear();
      _phone.clear();
      _email.clear();
      _notes.clear();

      _brandImagePath = null;
    });
  }

  // ------------------------------------------------------------
  // IMAGE PICKERS
  // ------------------------------------------------------------
 Future<void> _pickBrandImage() async {
  final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (picked == null) return;

  await Future.delayed(const Duration(milliseconds: 300));

  File safe = await resizeImage(File(picked.path));

  final savedPath = await DatabaseHelper.instance.saveBrandImage(safe);

  setState(() => _brandImagePath = savedPath);
}


Future<void> _pickBrandImageFromCamera() async {
  final picked = await ImagePicker().pickImage(source: ImageSource.camera);
  if (picked == null) return;

  await Future.delayed(const Duration(milliseconds: 300));

  File safe = await resizeImage(File(picked.path));

  final savedPath = await DatabaseHelper.instance.saveBrandImage(safe);

  setState(() => _brandImagePath = savedPath);
}

  // ------------------------------------------------------------
  // SAVE BRAND
  // ------------------------------------------------------------
  Future<void> _saveBrandInfo() async {
    if (!_formKey.currentState!.validate()) return;

    final db = DatabaseHelper.instance;

    final info = BrandInfo(
      id: _selectedBrand?.id,
      brandImagePath: _brandImagePath,
      brandName: _brandName.text.trim(),
      brandRegistration: _brandReg.text.trim(),
      brandLocation: _brandLocation.text.trim(),
      brandExpiration: _brandExpiration.text.trim(),
      registrationState: _state.text.trim(),
      ownerName: _ownerName.text.trim(),
      coOwners: null,
      ranchName: _ranchName.text.trim(),
      mailingAddress: _mailingAddress.text.trim(),
      ranchAddress: _ranchAddress.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      zip: _zip.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      notes: _notes.text.trim(),
      certificateImagePath: null,
    );

    if (_selectedBrand == null) {
      await db.insertBrand(info);
    } else {
      await db.updateBrand(info);
    }

    await _loadBrands();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedBrand == null ? "Brand Created" : "Brand Updated",
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DATE PICKER
  // ------------------------------------------------------------
  Widget _dateField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: now,
            firstDate: DateTime(1990),
            lastDate: DateTime(now.year + 20),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  dialogTheme: DialogThemeData(
                    backgroundColor: Colors.brown.shade900,
                  ),
                ),
                child: child!,
              );
            },
          );

          if (!mounted) return;

          if (picked != null) {
            controller.text =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          }
        },
        child: IgnorePointer(
          child: TextFormField(
            controller: controller,
            validator: (v) => v == null || v.isEmpty ? "Required" : null,
            decoration: InputDecoration(
              labelText: label,
              labelStyle: TextStyle(color: Colors.brown.shade300),
              filled: true,
              fillColor: Colors.brown.shade800,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.brown.shade600),
              ),
            ),
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // STATE DROPDOWN
  // ------------------------------------------------------------
  Widget _stateDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: _state.text.isNotEmpty ? _state.text : null,
        items: _states.map((abbr) {
          return DropdownMenuItem(
            value: abbr,
            child: Text(abbr, style: const TextStyle(color: Colors.white)),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _state.text = value ?? "";
          });
        },
        decoration: InputDecoration(
          labelText: "State",
          labelStyle: TextStyle(color: Colors.brown.shade300),
          filled: true,
          fillColor: Colors.brown.shade800,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.brown.shade600),
          ),
        ),
        dropdownColor: Colors.brown.shade800,
        validator: (v) => v == null || v.isEmpty ? "Required" : null,
      ),
    );
  }

  // ------------------------------------------------------------
  // TEXT FIELD (with optional formatters)
  // ------------------------------------------------------------
  Widget _textField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    bool required = false,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? "Required" : null
            : null,
        inputFormatters: formatters,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.brown.shade300),
          filled: true,
          fillColor: Colors.brown.shade800,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.brown.shade600),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BRAND CARDS
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  GestureDetector(
                    onTap: _createNewBrand,
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: Colors.brown.shade800,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.brown.shade400),
                      ),
                      child: const Center(
                        child: Icon(Icons.add, size: 32, color: Colors.white),
                      ),
                    ),
                  ),
                  ..._brands.map((brand) {
                    return GestureDetector(
                      onTap: () => _selectBrand(brand),
                      child: Container(
                        width: 140,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.brown.shade700,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedBrand?.id == brand.id
                                ? Colors.amber
                                : Colors.brown.shade400,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundImage: brand.brandImagePath != null
                                  ? FileImage(File(brand.brandImagePath!))
                                  : null,
                              child: brand.brandImagePath == null
                                  ? const Icon(Icons.image, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              brand.brandName ?? "Unnamed",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // BRAND IMAGE PICKER
            Center(
              child: Column(
                children: [
                  InkWell(
                    onTap: _pickBrandImage,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.brown.shade800,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.brown.shade400,
                          width: 2,
                        ),
                        image: _brandImagePath != null
                            ? DecorationImage(
                                image: FileImage(File(_brandImagePath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _brandImagePath == null
                          ? Center(
                              child: Text(
                                "Tap to Add Brand Image",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.brown.shade200,
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _pickBrandImageFromCamera,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Take Photo"),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _pickBrandImage,
                        icon: const Icon(Icons.photo_library),
                        label: const Text("Upload Photo"),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // FORM
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Brand Details"),
                  _textField("Brand Name", _brandName, required: true),
                  _textField("Registration Number", _brandReg),
                  _textField("Brand Location", _brandLocation),
                  _dateField("Expiration Date", _brandExpiration),

                  const SizedBox(height: 24),

                  _sectionTitle("Ranch / Owner Info"),
                  _textField("Ranch Name", _ranchName),
                  _textField("Owner Name", _ownerName),

                  _textField("Mailing Address", _mailingAddress),
                  _textField("Ranch Address", _ranchAddress),

                  _textField("City", _city),
                  _stateDropdown(),

                  _textField(
                    "ZIP",
                    _zip,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                  ),

                  _textField(
                    "Phone",
                    _phone,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                      _PhoneFormatter(),
                    ],
                  ),

                  _textField("Email", _email),
                  _textField("Notes", _notes, maxLines: 3),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveBrandInfo,
                          child: const Text("Save"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          child: const Text("Print"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // HELPERS
  // ------------------------------------------------------------
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.brown.shade200,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// PHONE FORMATTER ###-###-####
// ------------------------------------------------------------
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    String formatted = '';
    if (digits.length <= 3) {
      formatted = digits;
    } else if (digits.length <= 6) {
      formatted = "${digits.substring(0, 3)}-${digits.substring(3)}";
    } else {
      formatted =
          "${digits.substring(0, 3)}-${digits.substring(3, 6)}-${digits.substring(6)}";
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
