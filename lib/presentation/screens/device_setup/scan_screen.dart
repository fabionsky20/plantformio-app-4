import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/device.dart';
import '../../../services/ble_service.dart';
import '../../blocs/ble/ble_bloc.dart';
import 'wifi_config_screen.dart';

/// Screen for scanning and selecting BLE devices
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BleBloc(
        bleService: context.read<BleService>(),
      )..add(const BleCheckPermissions()),
      child: const _ScanScreenContent(),
    );
  }
}

class _ScanScreenContent extends StatelessWidget {
  const _ScanScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aggiungi Dispositivo'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<BleBloc, BleState>(
        listener: (context, state) {
          if (state.status == BleStatus.connected) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<BleBloc>(),
                  child: const WifiConfigScreen(),
                ),
              ),
            );
          }
          
          if (state.hasError && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                if (state.status == BleStatus.permissionsDenied)
                  _buildPermissionDenied(context)
                else if (state.status == BleStatus.bluetoothDisabled)
                  _buildBluetoothDisabled(context)
                else ...[
                  if (state.isScanning)
                    _buildScanning(context)
                  else
                    _buildScanButton(context, state),
                  const SizedBox(height: 16),
                  Expanded(child: _buildDeviceList(context, state)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bluetooth_searching,
              size: 40,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Cerca il tuo PlantMonitor',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Assicurati che il dispositivo sia acceso e nelle vicinanze',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDenied(BuildContext context) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bluetooth_disabled, size: 64, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text('Permessi Bluetooth necessari', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Per cercare dispositivi, concedi i permessi Bluetooth nelle impostazioni', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryColor), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: () => context.read<BleBloc>().add(const BleCheckPermissions()), child: const Text('Riprova')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBluetoothDisabled(BuildContext context) {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bluetooth_disabled, size: 64, color: AppTheme.warningColor),
              const SizedBox(height: 16),
              Text('Bluetooth disattivato', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Attiva il Bluetooth per cercare dispositivi PlantMonitor', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryColor), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: () => context.read<BleBloc>().add(const BleCheckPermissions()), child: const Text('Riprova')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanning(BuildContext context) {
    return Column(
      children: [
        const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(height: 8),
        Text('Ricerca in corso...', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryColor)),
        TextButton(onPressed: () => context.read<BleBloc>().add(const BleStopScan()), child: const Text('Annulla')),
      ],
    );
  }

  Widget _buildScanButton(BuildContext context, BleState state) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: state.hasPermissions
              ? () => context.read<BleBloc>().add(const BleStartScan())
              : () => context.read<BleBloc>().add(const BleCheckPermissions()),
          icon: const Icon(Icons.search),
          label: Text(state.scannedDevices.isEmpty ? 'Cerca Dispositivi' : 'Cerca Ancora'),
        ),
        if (state.status == BleStatus.scanComplete && state.scannedDevices.isEmpty) ...[
          const SizedBox(height: 8),
          Text('Nessun dispositivo trovato', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondaryColor)),
        ],
      ],
    );
  }

  Widget _buildDeviceList(BuildContext context, BleState state) {
    if (state.scannedDevices.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.devices, size: 48, color: AppTheme.textHintColor),
              const SizedBox(height: 16),
              Text('I dispositivi trovati appariranno qui', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondaryColor), textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: state.scannedDevices.length,
      itemBuilder: (context, index) {
        final device = state.scannedDevices[index];
        return _DeviceListItem(
          device: device,
          isConnecting: state.status == BleStatus.connecting && state.selectedDevice?.id == device.id,
          onTap: () => context.read<BleBloc>().add(BleConnect(device)),
        );
      },
    );
  }
}

class _DeviceListItem extends StatelessWidget {
  final ScannedBleDevice device;
  final bool isConnecting;
  final VoidCallback onTap;

  const _DeviceListItem({required this.device, required this.isConnecting, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: device.isPlantMonitor ? AppTheme.primaryColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(device.isPlantMonitor ? Icons.eco : Icons.bluetooth, color: device.isPlantMonitor ? AppTheme.primaryColor : Colors.grey),
        ),
        title: Text(device.name, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Row(children: [_buildSignalIndicator(device.rssi), const SizedBox(width: 8), Text(device.signalStrength, style: Theme.of(context).textTheme.bodySmall)]),
        trailing: isConnecting ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.chevron_right),
        onTap: isConnecting ? null : onTap,
      ),
    );
  }

  Widget _buildSignalIndicator(int rssi) {
    final bars = rssi >= -50 ? 4 : rssi >= -60 ? 3 : rssi >= -70 ? 2 : 1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) => Container(
        width: 3, height: 6 + (index * 2).toDouble(), margin: const EdgeInsets.only(right: 1),
        decoration: BoxDecoration(color: index < bars ? AppTheme.primaryColor : Colors.grey.shade300, borderRadius: BorderRadius.circular(1)),
      )),
    );
  }
}
