import 'dart:async';
import 'dart:io';


import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:ranch_app/utils/permissions.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fb;

import '../widgets/photo_section.dart';
import '../widgets/identification_section.dart';
import '../widgets/birth_section.dart';
import '../widgets/parent_section.dart';

import '../database/database_helper.dart';
import '../models/animal.dart';
import '../theme.dart';
import 'parent_selector_screen.dart';




class AddAnimalScreen extends StatefulWidget {
  final int? animalId;

  const AddAnimalScreen({super.key, this.animalId});

  @override
  State<AddAnimalScreen> createState() => _AddAnimalScreenState();
}

class _AddAnimalScreenState extends State<AddAnimalScreen> {
  final _formKey = GlobalKey<FormState>();

  // ------------------------------------------------------------
  // MAIN ANIMAL CONTROLLERS
  // ------------------------------------------------------------
  final _tagController = TextEditingController();
  final _otherTagColorController = TextEditingController();
  final _eidController = TextEditingController();
  final _breedController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _birthWeightController = TextEditingController();
  final _notesController = TextEditingController();

  // Custom species controller
  final _customSpeciesController = TextEditingController();

  // ------------------------------------------------------------
  // STATE
  // ------------------------------------------------------------
  String? _selectedSpecies;
  String? _selectedSex;
  String? _selectedTagColor;
  bool _eidEnabled = false;
  bool _parentToggle = false;
  File? _photoFile;

  // ------------------------------------------------------------
  // NEW PARENT ENTRY SYSTEM
  // ------------------------------------------------------------

  // DAM
  final TextEditingController _damTagController = TextEditingController();
  final TextEditingController _damBreedController = TextEditingController();
  String? _damTagColor;
  final TextEditingController _damOtherColorController =
      TextEditingController();
  Animal? _selectedExistingDam;

  // SIRE
  final TextEditingController _sireTagController = TextEditingController();
  final TextEditingController _sireBreedController = TextEditingController();
  String? _sireTagColor;
  final TextEditingController _sireOtherColorController =
      TextEditingController();
  Animal? _selectedExistingSire;

  // Add parents to Breeding Group toggle
  bool _addParentsToBreedingGroup = false;

  // ------------------------------------------------------------
  // EDIT MODE
  // ------------------------------------------------------------
  Animal? _existingAnimal;
  bool _loading = true;

  // ------------------------------------------------------------
  // BLE
  // ------------------------------------------------------------
  StreamSubscription<List<int>>? _bleSub;

  // ------------------------------------------------------------
  // SPECIES → SEX MAP
  // ------------------------------------------------------------
  final Map<String, List<String>> speciesSexMap = {
    "Cattle": ["Bull", "Cow", "Steer", "Heifer"],
    "Sheep": ["Ram", "Ewe", "Wether"],
    "Goats": ["Buck", "Doe", "Wether"],
    "Pigs": ["Boar", "Sow", "Barrow", "Gilt"],
    "Horses": ["Stallion", "Mare", "Gelding"],
    "Bison": ["Bull", "Cow"],
    "Llamas": ["Male", "Female"],
    "Alpacas": ["Male", "Female"],
    "Other": ["Male", "Female"],
  };

  // ------------------------------------------------------------
  // TAG COLORS
  // ------------------------------------------------------------
  final List<String> tagColors = [
    "None",
    "Red",
    "Blue",
    "Green",
    "Yellow",
    "Orange",
    "Purple",
    "White",
    "Black",
    "Other",
  ];

  @override
  void initState() {
    super.initState();
    // Defer heavy edit‑loading until after first frame to avoid blocking startup.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIfEditing();
    });
  }

  @override
  void dispose() {
    _bleSub?.cancel();

    // Main animal controllers
    _tagController.dispose();
    _otherTagColorController.dispose();
    _eidController.dispose();
    _breedController.dispose();
    _birthDateController.dispose();
    _birthWeightController.dispose();
    _notesController.dispose();
    _customSpeciesController.dispose();

    // Parent controllers
    _damTagController.dispose();
    _damBreedController.dispose();
    _damOtherColorController.dispose();

    _sireTagController.dispose();
    _sireBreedController.dispose();
    _sireOtherColorController.dispose();

    super.dispose();
  }

   // ------------------------------------------------------------
  // IMAGE RESIZER (safe isolate)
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
  // SEX HELPERS FOR PARENTS
  // ------------------------------------------------------------
  String femaleSexForSpecies(String species) {
    switch (species) {
      case "Cattle":
        return "Cow";
      case "Sheep":
        return "Ewe";
      case "Goats":
        return "Doe";
      case "Pigs":
        return "Sow";
      case "Horses":
        return "Mare";
      case "Bison":
        return "Cow";
      default:
        return "Female";
    }
  }

  String maleSexForSpecies(String species) {
    switch (species) {
      case "Cattle":
        return "Bull";
      case "Sheep":
        return "Ram";
      case "Goats":
        return "Buck";
      case "Pigs":
        return "Boar";
      case "Horses":
        return "Stallion";
      case "Bison":
        return "Bull";
      default:
        return "Male";
    }
  }

  // ------------------------------------------------------------
  // HANDLE SCANNED TAG
  // ------------------------------------------------------------
  void _handleScannedTag(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[^0-9]'), '');

    if (cleaned.isEmpty) return;

    setState(() {
      _eidController.text = cleaned;
      _tagController.text = cleaned;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Scanned EID: $cleaned")));
  }

  // ------------------------------------------------------------
  // BLE CONNECT
  // ------------------------------------------------------------
  Future<void> _connectBle(fb.BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 8));
      final services = await device.discoverServices();

      fb.BluetoothCharacteristic? notifyChar;

      for (final s in services) {
        for (final c in s.characteristics) {
          if (c.properties.notify) {
            notifyChar = c;
            break;
          }
        }
        if (notifyChar != null) break;
      }

      if (notifyChar == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No notify characteristic found")),
        );
        await device.disconnect();
        return;
      }

      await notifyChar.setNotifyValue(true);

      _bleSub?.cancel();
      _bleSub = notifyChar.onValueReceived.listen((data) {
        final scanned = String.fromCharCodes(data);
        _handleScannedTag(scanned);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("BLE connect failed: $e")));
    }
  }

  // ------------------------------------------------------------
  // LOAD IF EDITING (DEFERRED)
  // ------------------------------------------------------------
  Future<void> _loadIfEditing() async {
    if (widget.animalId == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }

    // Tiny delay to let first frame render before heavy work.
    await Future.delayed(const Duration(milliseconds: 30));

    final db = DatabaseHelper.instance;
    final animal = await db.getAnimalById(widget.animalId!);

    if (animal == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }

    _existingAnimal = animal;

    // -------------------------
    // MAIN FIELDS
    // -------------------------
    _tagController.text = animal.tag;
    _selectedSpecies = animal.species;
    _selectedSex = animal.sex;

    // Tag color
    if (animal.tagColor == null || animal.tagColor!.isEmpty) {
      _selectedTagColor = "None";
    } else if (tagColors.contains(animal.tagColor)) {
      _selectedTagColor = animal.tagColor;
    } else {
      _selectedTagColor = "Other";
      _otherTagColorController.text = animal.tagColor!;
    }

    // EID
    if (animal.eid != null && animal.eid!.isNotEmpty) {
      _eidEnabled = true;
      _eidController.text = animal.eid!;
    }

    // Other fields
    _birthDateController.text = animal.birthDate ?? "";
    _birthWeightController.text =
        animal.birthWeight != null ? animal.birthWeight!.toString() : "";
    _breedController.text = animal.breed ?? "";
    _notesController.text = animal.notes ?? "";

    // -------------------------
    // PARENTS
    // -------------------------
    _parentToggle = false;

    // DAM
    if (_existingAnimal!.dam != null &&
        _existingAnimal!.dam!.trim().isNotEmpty) {
      final dam = await db.getAnimalByTag(
        _existingAnimal!.dam!,
        _existingAnimal!.damColor,
      );

      _parentToggle = true;

      if (dam != null) {
        _selectedExistingDam = dam;
        _damTagController.text = dam.tag;
        _damTagColor = dam.tagColor ?? "None";
        _damBreedController.text = dam.breed ?? "";

        _existingAnimal = _existingAnimal!.copyWith(
          dam: dam.tag,
          damColor: dam.tagColor,
        );
      } else {
        _damTagController.text = _existingAnimal!.dam!;
        _damTagColor = _existingAnimal!.damColor ?? "None";

        _existingAnimal = _existingAnimal!.copyWith(
          dam: _existingAnimal!.dam,
          damColor: _existingAnimal!.damColor,
        );
      }
    }

    // SIRE
    if (_existingAnimal!.sire != null &&
        _existingAnimal!.sire!.trim().isNotEmpty) {
      final sire = await db.getAnimalByTag(
        _existingAnimal!.sire!,
        _existingAnimal!.sireColor,
      );

      _parentToggle = true;

      if (sire != null) {
        _selectedExistingSire = sire;
        _sireTagController.text = sire.tag;
        _sireTagColor = sire.tagColor ?? "None";
        _sireBreedController.text = sire.breed ?? "";

        _existingAnimal = _existingAnimal!.copyWith(
          sire: sire.tag,
          sireColor: sire.tagColor,
        );
      } else {
        _sireTagController.text = _existingAnimal!.sire!;
        _sireTagColor = _existingAnimal!.sireColor ?? "None";

        _existingAnimal = _existingAnimal!.copyWith(
          sire: _existingAnimal!.sire,
          sireColor: _existingAnimal!.sireColor,
        );
      }
    }

    // -------------------------
    // PHOTO (REFERENCE ONLY)
    // -------------------------
    if (animal.photoPath != null && animal.photoPath!.isNotEmpty) {
      _photoFile = File(animal.photoPath!);
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  // ------------------------------------------------------------
  // DATE PICKER
  // ------------------------------------------------------------
  Future<void> _pickBirthDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1990),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            dialogTheme: DialogThemeData(backgroundColor: RanchTheme.surface),
          ),
          child: child!,
        );
      },
    );

    if (!mounted) return;

    if (picked != null) {
      final formatted =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      setState(() => _birthDateController.text = formatted);
    }
  }

Future<void> safeTakePhoto({
  required BuildContext context,
  required Future<void> Function() onAllowed,
}) async {
  final allowed = await AppPermissions.ensureCamera();

  if (!context.mounted) return;   // ⭐ FIXES THE WARNING

  if (allowed) {
    await onAllowed();
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Camera permission denied")),
    );
  }
}

 // ------------------------------------------------------------
  // PHOTO PICKER
  // ------------------------------------------------------------
  
  Future<void> _pickPhoto() async {
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    builder: (_) => SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text("Take Photo"),
            onTap: () async {
              Navigator.pop(context);

              await safeTakePhoto(
                context: context,
                onAllowed: () async {
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                  );

                  if (!mounted) return;

                  if (picked != null) {
                    final resized = await resizeImage(File(picked.path));
                    final saved = await DatabaseHelper.instance.saveImage(resized);
                    setState(() => _photoFile = File(saved));
                  }
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text("Choose from Gallery"),
            onTap: () async {
              final picked = await ImagePicker().pickImage(
                source: ImageSource.gallery,
              );

              if (!mounted) return;
              Navigator.pop(context);

              if (picked != null) {
                final resized = await resizeImage(File(picked.path));
                final saved = await DatabaseHelper.instance.saveImage(resized);
                setState(() => _photoFile = File(saved));
              }
            },
          ),
          if (_photoFile != null)
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Remove Photo"),
              onTap: () {
                if (!mounted) return;
                Navigator.pop(context);
                setState(() => _photoFile = null);
              },
            ),
        ],
      ),
    ),
  );
}

  // ------------------------------------------------------------
  // CLEAR FORM
  // ------------------------------------------------------------
  void _clearForm() {
    setState(() {
      // Main form
      _formKey.currentState!.reset();
      _tagController.clear();
      _otherTagColorController.clear();
      _eidController.clear();
      _breedController.clear();
      _birthDateController.clear();
      _birthWeightController.clear();
      _notesController.clear();
      _customSpeciesController.clear();

      // Species & sex
      _selectedSpecies = null;
      _selectedSex = null;
      _selectedTagColor = null;
      _eidEnabled = false;

      // Photo
      _photoFile = null;

      // Parent toggle
      _parentToggle = false;

      // DAM
      _damTagController.clear();
      _damBreedController.clear();
      _damOtherColorController.clear();
      _damTagColor = null;
      _selectedExistingDam = null;

      // SIRE
      _sireTagController.clear();
      _sireBreedController.clear();
      _sireOtherColorController.clear();
      _sireTagColor = null;
      _selectedExistingSire = null;

      // Breeding group toggle
      _addParentsToBreedingGroup = false;
    });
  }

  // ------------------------------------------------------------
  // SAVE ANIMAL (PARENTS + GROUPS + DUP CHECKS)
  // ------------------------------------------------------------
  Future<void> _saveAnimal({required bool clearAfter}) async {
    if (!_formKey.currentState!.validate()) return;

    final db = DatabaseHelper.instance;

    // ------------------------------------------------------------
    // BUILD MAIN ANIMAL OBJECT
    // ------------------------------------------------------------
    final mainTag = _tagController.text.trim();

    final mainSpecies = _selectedSpecies == "Other"
        ? _customSpeciesController.text.trim()
        : _selectedSpecies!;

    final mainTagColor = _selectedTagColor == "Other"
        ? _otherTagColorController.text.trim()
        : (_selectedTagColor == "None" ? null : _selectedTagColor);

    var animal = Animal(
      id: _existingAnimal?.id,
      tag: mainTag,
      tagColor: mainTagColor,
      species: mainSpecies,
      sex: _selectedSex!,
      breed: _breedController.text.trim().isEmpty
          ? null
          : _breedController.text.trim(),
      birthDate: _birthDateController.text.trim().isEmpty
          ? null
          : _birthDateController.text.trim(),
      birthWeight: _birthWeightController.text.trim().isNotEmpty
          ? double.tryParse(_birthWeightController.text.trim())
          : null,
      eid: _eidEnabled ? _eidController.text.trim() : null,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      dam: null,
      sire: null,
    );

    // ------------------------------------------------------------
    // DUPLICATE CHECK
    // ------------------------------------------------------------
    final isUntagged = mainTagColor == null;
    final allAnimals = await db.getAllAnimalsAsModels();

    if (!isUntagged) {
      final conflictingMain = allAnimals.where((a) {
        final notes = a.notes?.toLowerCase() ?? "";
        final isSoldOrDead =
            notes.contains("[sold]") || notes.contains("[dead]");

        final sameIdentity =
            a.species == mainSpecies &&
            a.tag == mainTag &&
            a.tagColor == mainTagColor;

        final isSameRecord =
            _existingAnimal != null && a.id == _existingAnimal!.id;

        return sameIdentity && !isSoldOrDead && !isSameRecord;
      }).isNotEmpty;

      if (conflictingMain) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "An active $mainSpecies with tag $mainTagColor $mainTag already exists.",
            ),
          ),
        );
        return;
      }
    }
// ------------------------------------------------------------
// SAVE MAIN ANIMAL
// ------------------------------------------------------------
    if (_existingAnimal == null) {
      final newId = await db.insertAnimal(animal);
      animal = animal.copyWith(id: newId);
    } else {
      await db.updateAnimal(animal);
    }

    // ------------------------------------------------------------
    // HANDLE PARENTS (CREATE IF NEEDED)
    // ------------------------------------------------------------
String? damTag;
String? sireTag;
String? damColorToSave;
String? sireColorToSave;

// =========================
// DAM
// =========================
if (_parentToggle) {
  if (_selectedExistingDam != null) {
    // Using an existing dam
    damTag = _selectedExistingDam!.tag;
    damColorToSave = _selectedExistingDam!.tagColor;
  } else if (_damTagController.text.trim().isNotEmpty) {
    // Creating or linking a new dam
    final tag = _damTagController.text.trim();
    final color = _damTagColor == "Other"
        ? _damOtherColorController.text.trim()
        : (_damTagColor == "None" ? null : _damTagColor);

    final existing = await db.getAnimalByTag(tag, color);

    if (existing == null) {
      // Create new dam
      final dam = Animal(
        tag: tag,
        tagColor: color,
        species: mainSpecies,
        sex: femaleSexForSpecies(mainSpecies),
        breed: _damBreedController.text.trim().isEmpty
            ? null
            : _damBreedController.text.trim(),
      );
      await db.insertAnimal(dam);
    }

    // Assign to child animal
    damTag = tag;
    damColorToSave = color;
  }
}

// =========================
// SIRE
// =========================
if (_parentToggle) {
  if (_selectedExistingSire != null) {
    // Using an existing sire
    sireTag = _selectedExistingSire!.tag;
    sireColorToSave = _selectedExistingSire!.tagColor;
  } else if (_sireTagController.text.trim().isNotEmpty) {
    // Creating or linking a new sire
    final tag = _sireTagController.text.trim();
    final color = _sireTagColor == "Other"
        ? _sireOtherColorController.text.trim()
        : (_sireTagColor == "None" ? null : _sireTagColor);

    final existing = await db.getAnimalByTag(tag, color);

    if (existing == null) {
      // Create new sire
      final sire = Animal(
        tag: tag,
        tagColor: color,
        species: mainSpecies,
        sex: maleSexForSpecies(mainSpecies),
        breed: _sireBreedController.text.trim().isEmpty
            ? null
            : _sireBreedController.text.trim(),
      );
      await db.insertAnimal(sire);
    }

    // Assign to child animal
    sireTag = tag;
    sireColorToSave = color;
  }
}

    // ------------------------------------------------------------
    // UPDATE MAIN ANIMAL WITH PARENT TAGS + COLORS
    // ------------------------------------------------------------
    animal = animal.copyWith(
      dam: damTag,
      damColor: damColorToSave,
      sire: sireTag,
      sireColor: sireColorToSave,
    );

    await db.updateAnimal(animal);

    // ------------------------------------------------------------
    // ADD PARENTS TO BREEDING GROUP (NO DUPES, NO RECREATION)
    // ------------------------------------------------------------
    if (_addParentsToBreedingGroup) {
      final breedingGroup = await db.getOrCreateBreedingGroup();

      // DAM
      if (damTag != null && damTag.trim().isNotEmpty) {
        Animal? dam =
            await db.getAnimalByTag(damTag, damColorToSave) ??
            await db.getAnimalByTagSimple(damTag);

        if (dam != null) {
          await db.addAnimalToGroup(dam.id!, breedingGroup.id!);
        }
      }

      // SIRE
      if (sireTag != null && sireTag.trim().isNotEmpty) {
        Animal? sire =
            await db.getAnimalByTag(sireTag, sireColorToSave) ??
            await db.getAnimalByTagSimple(sireTag);

        if (sire != null) {
          await db.addAnimalToGroup(sire.id!, breedingGroup.id!);
        }
      }
    }

    // ------------------------------------------------------------
    // CLEAR OR CLOSE
    // ------------------------------------------------------------
    if (clearAfter) {
      _clearForm();
    } else {
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  // ------------------------------------------------------------
  // BLE‑ONLY SCANNER
  // ------------------------------------------------------------
  Future<void> _showScannerDialog() async {
    final bleDevices = <fb.BluetoothDevice>[];

    fb.FlutterBluePlus.startScan(timeout: const Duration(seconds: 30));

    await for (final results in fb.FlutterBluePlus.scanResults) {
      for (final r in results) {
        if (!bleDevices.any((d) => d.remoteId == r.device.remoteId)) {
          bleDevices.add(r.device);
        }
      }
      if (!mounted) return;

      if (bleDevices.isNotEmpty) break;
    }

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("EID Scanners"),
        content: SizedBox(
          height: 300,
          child: ListView(
            children: bleDevices.map((device) {
              return ListTile(
                title: Text(
                  device.platformName.isNotEmpty
                      ? device.platformName
                      : "Unknown",
                ),
                subtitle: Text(device.remoteId.str),
                onTap: () {
                  Navigator.pop(context);
                  _connectBle(device);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.animalId == null ? "Add Animal" : "Edit Animal"),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isEdit = widget.animalId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Animal" : "Add Animal"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Assuming you already have these custom widgets defined elsewhere.
                PhotoSection(photoFile: _photoFile, onPickPhoto: _pickPhoto),
                const SizedBox(height: 20),
                IdentificationSection(
                  tagController: _tagController,
                  otherTagColorController: _otherTagColorController,
                  eidController: _eidController,
                  customSpeciesController: _customSpeciesController,
                  selectedTagColor: _selectedTagColor,
                  selectedSpecies: _selectedSpecies,
                  selectedSex: _selectedSex,
                  eidEnabled: _eidEnabled,
                  tagColors: tagColors,
                  speciesSexMap: speciesSexMap,
                  onTagColorChanged: (v) =>
                      setState(() => _selectedTagColor = v),
                  onSpeciesChanged: (v) {
                    setState(() {
                      _selectedSpecies = v;
                      _selectedSex = null;

                      _parentToggle = false;
                      _selectedExistingDam = null;
                      _selectedExistingSire = null;
                      _damTagController.clear();
                      _sireTagController.clear();
                      _damBreedController.clear();
                      _sireBreedController.clear();
                      _damTagColor = null;
                      _sireTagColor = null;
                    });
                  },
                  onSexChanged: (v) => setState(() => _selectedSex = v),
                  onEidToggle: (value) {
                    setState(() => _eidEnabled = value);
                    if (value) {
                      _showScannerDialog();
                    } else {
                      _eidController.clear();
                    }
                  },
                ),
                const SizedBox(height: 20),
                BirthSection(
                  birthDateController: _birthDateController,
                  birthWeightController: _birthWeightController,
                  onPickBirthDate: _pickBirthDate,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _breedController,
                  decoration: const InputDecoration(
                    labelText: "Breed (optional)",
                  ),
                ),
                const SizedBox(height: 20),
                ParentSection(
                  parentToggle: _parentToggle,
                  onToggleChanged: (v) => setState(() => _parentToggle = v),
                  damTagController: _damTagController,
                  damBreedController: _damBreedController,
                  damTagColor: _damTagColor,
                  damOtherColorController: _damOtherColorController,
                  onDamColorChanged: (v) => setState(() => _damTagColor = v),
                  onSelectExistingDam: () async {
                    if (_selectedSpecies == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Select species first")),
                      );
                      return;
                    }

                    final result = await Navigator.push<Animal?>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ParentSelectorScreen(
                          species: _selectedSpecies!,
                          sex: femaleSexForSpecies(_selectedSpecies!),
                          isDam: true,
                        ),
                      ),
                    );

                    if (result != null) {
                      setState(() {
                        _selectedExistingDam = result;
                        _damTagController.text = result.tag;
                        _damTagColor = result.tagColor ?? "None";
                        _damBreedController.text = result.breed ?? "";
                      });
                    }
                  },
                  sireTagController: _sireTagController,
                  sireBreedController: _sireBreedController,
                  sireTagColor: _sireTagColor,
                  sireOtherColorController: _sireOtherColorController,
                  onSireColorChanged: (v) =>
                      setState(() => _sireTagColor = v),
                  onSelectExistingSire: () async {
                    if (_selectedSpecies == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Select species first")),
                      );
                      return;
                    }

                    final result = await Navigator.push<Animal?>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ParentSelectorScreen(
                          species: _selectedSpecies!,
                          sex: maleSexForSpecies(_selectedSpecies!),
                          isDam: false,
                        ),
                      ),
                    );

                    if (result != null) {
                      setState(() {
                        _selectedExistingSire = result;
                        _sireTagController.text = result.tag;
                        _sireTagColor = result.tagColor ?? "None";
                        _sireBreedController.text = result.breed ?? "";
                      });
                    }
                  },
                  addParentsToBreedingGroup: _addParentsToBreedingGroup,
                  onAddParentsToBreedingGroupChanged: (v) =>
                      setState(() => _addParentsToBreedingGroup = v),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Notes (optional)",
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _saveAnimal(clearAfter: false),
                        child: Text(isEdit ? "Save" : "Save & Close"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (!isEdit)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _saveAnimal(clearAfter: true),
                          child: const Text("Save & Add Another"),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
