import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../domain/water_test_log_model.dart';
import '../../data/water_test_repository.dart';

class AddWaterTestScreen extends ConsumerStatefulWidget {
  final String pondId;
  const AddWaterTestScreen({super.key, required this.pondId});

  @override
  ConsumerState<AddWaterTestScreen> createState() => _AddWaterTestScreenState();
}

class _AddWaterTestScreenState extends ConsumerState<AddWaterTestScreen> {
  final _nitrateController = TextEditingController();
  final _phController = TextEditingController();
  final _ammoniaController = TextEditingController();
  final _tempController = TextEditingController();
  final _notesController = TextEditingController();
  
  File? _selectedImage;
  bool _isSaving = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveTest() async {
    setState(() => _isSaving = true);
    try {
       final newLog = WaterTestLogModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          pondId: widget.pondId,
          userId: 'user1', // Replace with real auth ID eventually
          timestamp: DateTime.now(),
          nitrate: double.tryParse(_nitrateController.text),
          ph: double.tryParse(_phController.text),
          ammonia: double.tryParse(_ammoniaController.text),
          temperature: double.tryParse(_tempController.text),
          notes: _notesController.text,
       );

       await ref.read(waterTestRepositoryProvider).addWaterTest(newLog, imageFile: _selectedImage);
       
       if (mounted) Navigator.pop(context);
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save log: $e')));
    } finally {
       if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nitrateController.dispose();
    _phController.dispose();
    _ammoniaController.dispose();
    _tempController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Water Test'),
        actions: [
          if (_isSaving) 
             const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator.adaptive(strokeWidth: 2)))
          else 
             TextButton(onPressed: _saveTest, child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const Padding(
               padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
               child: Align(alignment: Alignment.centerLeft, child: Text('Parameters')),
            ),
            IosRoundedCard(
              child: Column(
                children: [
                  _ParameterField(label: 'Nitrate (NO3)', hint: '0.0 ppm', controller: _nitrateController),
                  const Divider(height: 1),
                  _ParameterField(label: 'pH Level', hint: '7.0', controller: _phController),
                  const Divider(height: 1),
                  _ParameterField(label: 'Ammonia (NH3)', hint: '0.0 ppm', controller: _ammoniaController),
                  const Divider(height: 1),
                  _ParameterField(label: 'Temperature', hint: '°C', controller: _tempController),
                ],
              ),
            ),
            
            const Padding(
               padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
               child: Align(alignment: Alignment.centerLeft, child: Text('Additional Info')),
            ),
            IosRoundedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   TextField(
                     controller: _notesController,
                     maxLines: 3,
                     decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Add an optional note about water clarity, fish behavior, etc.',
                     ),
                   ),
                   const Divider(),
                   InkWell(
                     onTap: _pickImage,
                     child: Padding(
                       padding: const EdgeInsets.symmetric(vertical: 12.0),
                       child: Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                            Icon(Icons.camera_alt, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(_selectedImage == null ? 'Attach Image' : 'Change Image', 
                                 style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                         ],
                       ),
                     ),
                   ),
                   if (_selectedImage != null) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(_selectedImage!, height: 150, width: double.infinity, fit: BoxFit.cover),
                      )
                   ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParameterField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;

  const _ParameterField({required this.label, required this.hint, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          Expanded(
            flex: 2,
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.end,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
