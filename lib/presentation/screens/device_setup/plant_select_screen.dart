import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/plant_type.dart';
import '../../blocs/ble/ble_bloc.dart';
import 'setup_complete_screen.dart';

/// Screen for selecting plant type
class PlantSelectScreen extends StatefulWidget {
  final String ssid;
  final String password;

  const PlantSelectScreen({
    super.key,
    required this.ssid,
    required this.password,
  });

  @override
  State<PlantSelectScreen> createState() => _PlantSelectScreenState();
}

class _PlantSelectScreenState extends State<PlantSelectScreen> {
  final _nameController = TextEditingController();
  PlantType? _selectedPlantType;
  bool _useCustomThresholds = false;
  
  // Custom threshold controllers
  final _tempMinController = TextEditingController();
  final _tempMaxController = TextEditingController();
  final _humidityMinController = TextEditingController();
  final _humidityMaxController = TextEditingController();
  final _moistureMinController = TextEditingController();
  final _moistureMaxController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _tempMinController.dispose();
    _tempMaxController.dispose();
    _humidityMinController.dispose();
    _humidityMaxController.dispose();
    _moistureMinController.dispose();
    _moistureMaxController.dispose();
    super.dispose();
  }

  void _updateThresholdControllers(PlantType plantType) {
    _tempMinController.text = plantType.defaults.tempMin.toString();
    _tempMaxController.text = plantType.defaults.tempMax.toString();
    _humidityMinController.text = plantType.defaults.humidityMin.toString();
    _humidityMaxController.text = plantType.defaults.humidityMax.toString();
    _moistureMinController.text = plantType.defaults.moistureMin.toString();
    _moistureMaxController.text = plantType.defaults.moistureMax.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scegli la Pianta'),
      ),
      body: BlocConsumer<BleBloc, BleState>(
        listener: (context, state) {
          if (state.status == BleStatus.configurationSent) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => SetupCompleteScreen(
                  deviceName: _nameController.text.trim(),
                  plantType: _selectedPlantType!,
                ),
              ),
              (route) => route.isFirst,
            );
          }
          
          if (state.status == BleStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
          
          if (state.status == BleStatus.disconnected) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Connessione persa con il dispositivo'),
                backgroundColor: AppTheme.errorColor,
              ),
            );
            Navigator.popUntil(context, (route) => route.isFirst);
          }
        },
        builder: (context, state) {
          final isSending = state.status == BleStatus.sendingConfiguration;
          
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Device name
                  Text(
                    'Nome del dispositivo',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Es: Basilico Cucina',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                    enabled: !isSending,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Plant type selection
                  Text(
                    'Tipo di pianta',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  
                  _buildPlantTypeGrid(isSending),
                  
                  // Custom thresholds toggle
                  if (_selectedPlantType != null) ...[
                    const SizedBox(height: 24),
                    
                    SwitchListTile(
                      title: const Text('Personalizza parametri'),
                      subtitle: const Text('Modifica i valori ideali per la tua pianta'),
                      value: _useCustomThresholds,
                      onChanged: isSending ? null : (value) {
                        setState(() {
                          _useCustomThresholds = value;
                          if (value) {
                            _updateThresholdControllers(_selectedPlantType!);
                          }
                        });
                      },
                    ),
                    
                    if (_useCustomThresholds) ...[
                      const SizedBox(height: 16),
                      _buildThresholdInputs(isSending),
                    ],
                  ],
                  
                  const SizedBox(height: 32),
                  
                  // Submit button
                  ElevatedButton(
                    onPressed: isSending || _selectedPlantType == null || _nameController.text.trim().isEmpty
                        ? null
                        : _onSubmit,
                    child: isSending
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Configura Dispositivo'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlantTypeGrid(bool disabled) {
    final plantTypes = PredefinedPlantTypes.all;
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.9,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: plantTypes.length,
      itemBuilder: (context, index) {
        final plantType = plantTypes[index];
        final isSelected = _selectedPlantType?.id == plantType.id;
        
        return _PlantTypeCard(
          plantType: plantType,
          isSelected: isSelected,
          onTap: disabled ? null : () {
            setState(() {
              _selectedPlantType = plantType;
              if (_nameController.text.isEmpty) {
                _nameController.text = plantType.name;
              }
              _useCustomThresholds = false;
            });
          },
        );
      },
    );
  }

  Widget _buildThresholdInputs(bool disabled) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRangeInput(
              label: 'Temperatura (°C)',
              icon: Icons.thermostat_outlined,
              color: AppTheme.temperatureColor,
              minController: _tempMinController,
              maxController: _tempMaxController,
              disabled: disabled,
            ),
            const SizedBox(height: 16),
            _buildRangeInput(
              label: 'Umidità aria (%)',
              icon: Icons.water_drop_outlined,
              color: AppTheme.humidityColor,
              minController: _humidityMinController,
              maxController: _humidityMaxController,
              disabled: disabled,
            ),
            const SizedBox(height: 16),
            _buildRangeInput(
              label: 'Umidità terreno (%)',
              icon: Icons.grass_outlined,
              color: AppTheme.moistureColor,
              minController: _moistureMinController,
              maxController: _moistureMaxController,
              disabled: disabled,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeInput({
    required String label,
    required IconData icon,
    required Color color,
    required TextEditingController minController,
    required TextEditingController maxController,
    required bool disabled,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(label, style: Theme.of(context).textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: minController,
                decoration: const InputDecoration(labelText: 'Min'),
                keyboardType: TextInputType.number,
                enabled: !disabled,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: maxController,
                decoration: const InputDecoration(labelText: 'Max'),
                keyboardType: TextInputType.number,
                enabled: !disabled,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onSubmit() {
    PlantThresholds? customThresholds;
    
    if (_useCustomThresholds) {
      customThresholds = PlantThresholds(
        tempMin: double.tryParse(_tempMinController.text) ?? _selectedPlantType!.defaults.tempMin,
        tempMax: double.tryParse(_tempMaxController.text) ?? _selectedPlantType!.defaults.tempMax,
        humidityMin: double.tryParse(_humidityMinController.text) ?? _selectedPlantType!.defaults.humidityMin,
        humidityMax: double.tryParse(_humidityMaxController.text) ?? _selectedPlantType!.defaults.humidityMax,
        moistureMin: double.tryParse(_moistureMinController.text) ?? _selectedPlantType!.defaults.moistureMin,
        moistureMax: double.tryParse(_moistureMaxController.text) ?? _selectedPlantType!.defaults.moistureMax,
        lightHoursMin: _selectedPlantType!.defaults.lightHoursMin,
      );
    }
    
    // Generate unique device ID (simple incrementing for now)
    final deviceId = DateTime.now().millisecondsSinceEpoch % 1000;
    
    context.read<BleBloc>().add(BleSendConfiguration(
      ssid: widget.ssid,
      password: widget.password,
      plantType: _selectedPlantType!,
      deviceId: deviceId,
      customThresholds: customThresholds,
    ));
  }
}

class _PlantTypeCard extends StatelessWidget {
  final PlantType plantType;
  final bool isSelected;
  final VoidCallback? onTap;

  const _PlantTypeCard({
    required this.plantType,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              plantType.emoji,
              style: const TextStyle(fontSize: 32),
            ),
            const SizedBox(height: 4),
            Text(
              plantType.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? AppTheme.primaryColor : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
