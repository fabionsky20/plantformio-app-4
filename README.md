# PlantMonitor - Sistema IoT per Monitoraggio Piante

Sistema completo per il monitoraggio di piante da interno/esterno utilizzando ESP32, un'app Flutter e un backend Node.js.

## 📁 Struttura del Progetto

```
plantmonitor/
├── plantmonitor_app/          # App Flutter (iOS/Android)
├── plantmonitor_backend/      # Backend Node.js + MongoDB
└── plantmonitor_architecture.md  # Documentazione architettura
```

## 🌿 Funzionalità

### App Mobile
- **Configurazione dispositivi via BLE**: Scansione e configurazione di dispositivi PlantMonitor ESP32
- **Selezione tipo pianta**: 9 tipi predefiniti con soglie ottimali
- **Dashboard dispositivi**: Visualizzazione stato in tempo reale
- **Telemetria**: Temperatura, umidità aria, umidità terreno, luce
- **Notifiche push**: Alert quando i valori escono dalle soglie ideali
- **Multi-dispositivo**: Supporto per più dispositivi per installazione

### Backend
- **API REST**: Gestione dispositivi, telemetria, alert
- **MQTT Client**: Ricezione dati telemetria da HiveMQ Cloud
- **Alert Engine**: Generazione automatica alert basata su soglie
- **Push Notifications**: Firebase Cloud Messaging
- **MongoDB**: Persistenza dati con TTL per telemetria

### ESP32 (Firmware esistente)
- **BLE UART**: Ricezione configurazione WiFi e parametri pianta
- **WiFi**: Connessione alla rete domestica
- **MQTT over TLS**: Invio telemetria a HiveMQ Cloud
- **Sensori**: DHT (temp/umidità), sensore umidità terreno, fotoresistenza

## 🚀 Quick Start

### 1. Backend

```bash
cd plantmonitor_backend

# Copia e configura environment
cp .env.example .env
# Modifica .env con le tue credenziali

# Installa dipendenze
npm install

# Avvia MongoDB (se locale)
mongod

# Avvia il server
npm run dev
```

### 2. App Flutter

```bash
cd plantmonitor_app

# Installa dipendenze
flutter pub get

# Avvia in debug
flutter run
```

### 3. Configurazione Firebase (per notifiche)

1. Crea progetto su [Firebase Console](https://console.firebase.google.com)
2. Aggiungi app Android e iOS
3. Scarica `google-services.json` (Android) e `GoogleService-Info.plist` (iOS)
4. Genera chiave privata per Admin SDK e aggiungi a `.env`

## 📡 Protocollo BLE

### UUIDs (Nordic UART Service)
- **Service**: `6E400001-B5A3-F393-E0A9-E50E24DCCA9E`
- **RX (Write)**: `6E400002-B5A3-F393-E0A9-E50E24DCCA9E`
- **TX (Notify)**: `6E400003-B5A3-F393-E0A9-E50E24DCCA9E`

### Formato Configurazione
```
["<ssid>", "<password>", plantTypeId, tempMin, tempMax, humidityMin, humidityMax, moistureMin, moistureMax, lightHoursMin, deviceId]
```

**Esempio:**
```
["HomeWiFi", "secret123", 1, 18, 28, 50, 70, 40, 60, 6, 42]
```

## 📊 API Endpoints

| Method | Endpoint | Descrizione |
|--------|----------|-------------|
| GET | `/api/v1/plant-types` | Lista tipi pianta |
| POST | `/api/v1/installations` | Registra installazione app |
| PUT | `/api/v1/installations/:id/fcm-token` | Aggiorna FCM token |
| GET | `/api/v1/devices` | Lista dispositivi |
| POST | `/api/v1/devices` | Registra dispositivo |
| GET | `/api/v1/devices/:id` | Dettaglio dispositivo |
| GET | `/api/v1/devices/:id/telemetry` | Storico telemetria |
| GET | `/api/v1/devices/:id/telemetry/latest` | Ultima lettura |
| GET | `/api/v1/alerts` | Lista alert |
| PUT | `/api/v1/alerts/:id/acknowledge` | Marca alert letto |

**Headers richiesti:**
```
X-Installation-ID: <uuid-v4>
Content-Type: application/json
```

## 🌱 Tipi di Pianta Predefiniti

| ID | Nome | Temp (°C) | Umidità (%) | Terreno (%) |
|----|------|-----------|-------------|-------------|
| 0 | Generica | 15-30 | 40-70 | 30-70 |
| 1 | Basilico | 18-28 | 50-70 | 40-60 |
| 2 | Pomodoro | 18-30 | 60-80 | 50-70 |
| 3 | Menta | 15-25 | 50-70 | 50-70 |
| 4 | Rosmarino | 10-30 | 30-60 | 20-40 |
| 5 | Peperoncino | 20-32 | 50-70 | 40-60 |
| 6 | Lattuga | 10-22 | 60-80 | 50-70 |
| 7 | Orchidea | 18-25 | 60-80 | 30-50 |
| 8 | Succulenta | 10-35 | 20-50 | 10-30 |

## 🔔 Sistema Alert

Gli alert vengono generati automaticamente quando:

| Tipo | Condizione | Severità |
|------|------------|----------|
| `temp_low` | temp < min - 2°C | warning |
| `temp_critical_low` | temp < min - 5°C | critical |
| `temp_high` | temp > max + 2°C | warning |
| `temp_critical_high` | temp > max + 5°C | critical |
| `moisture_low` | moisture < min - 5% | warning |
| `moisture_critical` | moisture < min - 15% | critical |
| `device_offline` | no data > 15 min | critical |

## 🔧 Modifiche Richieste al Firmware ESP32

Per integrare completamente l'app, aggiungi al firmware:

### 1. Risposta BLE dopo configurazione

In `iot_task.cpp`, funzione `handleBleConfiguring()`:

```cpp
if (ConfigHandler::save(cfg)) {
    bleController->sendText("{\"status\":\"ok\"}");
    // ...
} else {
    bleController->sendText("{\"status\":\"error\",\"msg\":\"Save failed\"}");
}
```

### 2. Uso parametri pianta

I parametri vengono salvati in `AppConfig.params[]`:
- `params[0]` = plantTypeId
- `params[1]` = tempMin
- `params[2]` = tempMax
- ... (vedi documentazione)

Usa questi valori per calcolare lo status nella telemetria.

## 📱 Screenshot

*Da aggiungere*

## 🛠 Tech Stack

- **Mobile**: Flutter 3.x, BLoC, flutter_blue_plus
- **Backend**: Node.js, Express, MongoDB, MQTT.js
- **Push**: Firebase Cloud Messaging
- **IoT**: ESP32, NimBLE, WiFi, MQTT over TLS

## 📄 Licenza

MIT License

## 👤 Autore

PlantMonitor IoT Project
