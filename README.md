# Smart Tracker & Care (SmartCare & GeoTracker) 🛰️🛡️
> **Sistema Móvil IoT de Teleasistencia, Rastreo Georreferenciado en Tiempo Real y Detección Temprana de Incidentes para Personas en Situación de Vulnerabilidad**

**Asignatura:** Plataformas Emergentes (2026B)  
**Docente:** M.Sc. Ing. Rene Alonso Nieto Valencia  
**Escuela Profesional:** Ingeniería de Sistemas — Universidad Nacional de San Agustín de Arequipa (UNSA)  

---

## 👥 1. Integrantes del Equipo y Asignación Modular

| N° | Integrante | Rol Asignado | Módulo Técnico Asignado | Rama Git Asignada |
| :---: | :--- | :--- | :--- | :--- |
| **1** | **Mendoza Hilasaca, Emerson Danny** *(Lead / Backend)* | Arquitectura Cloud, Broker MQTT & Orquestador | `lib/modules/cloud_comms/` + `lib/core/` | `feature/modulo-2-cloud-comms` |
| **2** | **Ponce de León Aguilar, Marco** | Frontend Flutter UI/UX, Mapas y Alertas | `lib/modules/presentation/` | `feature/modulo-3-presentation-ui` |
| **3** | **Concepción Contreras, Claudia** | Adquisición Cinemática IoT, Acelerometría y GPS | `lib/modules/sensor_iot/` | `feature/modulo-1-sensor-iot` |

---

## 📐 2. Metodología SSD (Subsystem Specification & Design)

Para garantizar un desarrollo ágil, colaborativo y sin conflictos entre los 3 integrantes, el proyecto se rige estrictamente bajo la metodología **SSD (Subsystem Specification & Design)**:

1. **Desacoplamiento Absoluto:** Ningún módulo puede importar o llamar directamente código interno de otro módulo. Todos los módulos se comunican exclusivamente a través de **Eventos Inmutables** y **DTOs (Data Transfer Objects)** administrados por el **Orquestador Central**.
2. **Contratos Inmutables (Contract-First):** Todo intercambio de información entre la nube, el sensor y la interfaz de usuario debe ceñirse a los esquemas formales JSON definidos en `docs/contracts/`.
3. **Mocks para Desarrollo Paralelo:** Cada integrante cuenta con implementaciones simuladas (*Mocks*) que le permiten programar y probar su módulo de forma independiente, sin esperar a que sus compañeros terminen el suyo.

```
                               ┌────────────────────────────────────────────────────────┐
                               │                 ORQUESTADOR CENTRAL                    │
                               │            (AppOrchestrator - lib/core/)               │
                               └───────────▲────────────────┬───────────────────▲────────┘
                                           │                │                   │
                              TelemetryDTO │         CommandDTO     RenderState │
                              AlertDTO     │         Dispatched     Events      │
                                           │                │                   │
             ┌─────────────────────────────┴──┐   ┌─────────▼──────────────┐   ┌┴───────────────────────────────┐
             │    MÓDULO 1: SENSOR IOT        │   │ MÓDULO 2: CLOUD COMMS  │   │    MÓDULO 3: PRESENTATION     │
             │ (lib/modules/sensor_iot/)      │   │(lib/modules/cloud_comms│   │ (lib/modules/presentation/)   │
             │                                │   │                        │   │                               │
             │ • Lectura Acelerómetro         │   │ • Cliente MQTT / TLS   │   │ • Mapa Interactivo (OSM/Mapbox│
             │ • Algoritmo Vector de Caída    │   │ • Despacho de Comandos │   │ • Botón "Localizar Ahora"     │
             │ • Coordenadas GPS / GNSS       │   │ • Reconexión y Colas   │   │ • Selector de Geocercas       │
             │                                │   │ • Parseo JSON Schemas  │   │ • Alarma Acústica SOS         │
             │ Responsable: Claudia           │   │ Responsable: Emerson   │   │ Responsable: Marco            │
             └────────────────────────────────┘   └────────────────────────┘   └───────────────────────────────┘
```

---

## 🚫 3. Restricciones Arquitectónicas Estrictas por Módulo

Para evitar errores de compilación y fallos de integración, cada integrante debe respetar sus límites de diseño:

### 🔹 Módulo 1: Sensor & Hardware IoT (`lib/modules/sensor_iot/`) — *Claudia Concepción*
* **Lo que SÍ debe hacer:**
  * Leer acelerometría triaxial ($X, Y, Z$) y calcular la magnitud del vector: $A = \sqrt{X^2 + Y^2 + Z^2}$.
  * Detectar impactos mecánicos súbitos ($A > 3.0g$) seguidos de inactividad ($< 0.15g$ por $> 5$ segundos).
  * Obtener coordenadas satelitales (Latitud, Longitud, Altitud, Precisión).
  * Emitir instancias tipadas de `TelemetryDTO` y `AlertDTO` hacia el Orquestador.
* **Lo que NO debe hacer (Restricciones):**
  * ❌ **Prohibido** crear clientes de red o conexiones HTTP/MQTT.
  * ❌ **Prohibido** importar o modificar widgets visuales de Flutter.

### 🔹 Módulo 2: Cloud Communications & Core (`lib/modules/cloud_comms/` + `lib/core/`) — *Emerson Mendoza*
* **Lo que SÍ debe hacer:**
  * Gestionar la conexión MQTT segura con el Broker en la nube (HiveMQ / Mosquitto).
  * Serializar y deserializar los JSON respetando los esquemas formales de `docs/contracts/`.
  * Publicar en los tópicos de telemetría y suscribirse a los tópicos de comandos entrantes.
  * Mantener el bus de eventos del `AppOrchestrator` operativo para distribuir datos al frontend.
* **Lo que NO debe hacer (Restricciones):**
  * ❌ **Prohibido** alterar el algoritmo de detección cinemática de caídas.
  * ❌ **Prohibido** diseñar pantallas o elementos de interfaz de usuario.

### 🔹 Módulo 3: UI/UX & Presentación (`lib/modules/presentation/`) — *Marco Ponce de León*
* **Lo que SÍ debe hacer:**
  * Renderizar el mapa en tiempo real con marcadores animados de ubicación.
  * Implementar el botón interactivo **"Localizar Ahora"** que emita un evento de comando al Orquestador.
  * Mostrar el diálogo de alarma con sonido de alta prioridad y vibración al recibir una alerta de caída.
  * Permitir configurar el radio de geocerca perimetral (en metros).
* **Lo que NO debe hacer (Restricciones):**
  * ❌ **Prohibido** conectarse directamente al broker MQTT sin pasar por el Orquestador.
  * ❌ **Prohibido** interactuar con sensores nativos de bajo nivel.

---

## 🔄 4. Diagramas de Secuencia del Sistema (SSD)

### 📊 SSD 01: Detección Automática de Caída e Impacto Mecánico
```mermaid
sequenceDiagram
    autonumber
    actor Persona as Persona Vulnerable
    participant M1 as Módulo 1 (Sensores IoT)
    participant Core as Orquestador Central
    participant M2 as Módulo 2 (Cloud MQTT)
    participant Broker as Broker Cloud (HiveMQ)
    participant M3 as Módulo 3 (UI Familiar)
    actor Familiar as Cuidador / Familiar

    Persona->>M1: Sufre caída brusca (Impacto > 3.0g + Inmovilidad)
    M1->>M1: Ejecuta algoritmo de confirmación de caída
    M1->>M1: Captura coordenadas satelitales GPS inmediatas
    M1->>Core: emit(AlertEvent(FALL_IMPACT, lat, lng, 3.85g))
    Core->>M2: dispatchAlert(AlertPayloadContract)
    M2->>Broker: MQTT PUBLISH "smartcare/v1/dev-01/alerts"
    Broker-->>M2: ACK 200
    M2->>Core: onRemoteAlertReceived(AlertDTO)
    Core->>M3: updateState(EmergencyState(FALL_IMPACT))
    M3->>M3: Reproduce alarma sonora crítica + vibración continua
    M3->>Familiar: Muestra diálogo de emergencia con botón "Ver en Mapa" y "Llamar 106"
```

---

### 📊 SSD 02: Petición de Rastreo Georreferenciado Bajo Demanda ("Localizar Ahora")
```mermaid
sequenceDiagram
    autonumber
    actor Familiar as Cuidador / Familiar
    participant M3 as Módulo 3 (UI Familiar)
    participant Core as Orquestador Central
    participant M2 as Módulo 2 (Cloud MQTT)
    participant Broker as Broker Cloud (HiveMQ)
    participant M1 as Módulo 1 (Nodo Sensor Remoto)

    Familiar->>M3: Presiona botón "Localizar Ahora"
    M3->>Core: dispatchCommand(REQUEST_LOCATION_NOW)
    Core->>M2: sendCommand(CommandPayloadContract)
    M2->>Broker: MQTT PUBLISH "smartcare/v1/dev-01/commands"
    Broker->>M1: MQTT RECEIVE "REQUEST_LOCATION_NOW"
    M1->>M1: Activa antena GPS y calcula latitud/longitud fresca
    M1->>Broker: MQTT PUBLISH "smartcare/v1/dev-01/telemetry"
    Broker->>M2: MQTT RECEIVE TelemetryPayloadContract
    M2->>Core: onTelemetryReceived(TelemetryDTO)
    Core->>M3: updateLocationState(lat, lng, accuracy)
    M3->>Familiar: Centra el mapa animado sobre la ubicación en tiempo real
```

---

## 📄 5. Contratos de Comunicación JSON (Especificaciones Formales)

Todos los mensajes se transmiten en formato JSON bajo los contratos inmutables ubicados en `docs/contracts/`:

### 📡 5.1. Tópico de Telemetría: `smartcare/v1/{device_id}/telemetry`
```json
{
  "device_id": "dev-unsa-001",
  "timestamp": "2026-11-27T18:45:00Z",
  "coordinates": {
    "latitude": -16.409047,
    "longitude": -71.537451,
    "accuracy": 3.5,
    "altitude": 2325.0,
    "speed": 0.8
  },
  "motion": {
    "magnitude_g": 0.98,
    "is_static": false,
    "fall_detected": false
  },
  "battery_level": 88,
  "status": "NORMAL"
}
```

### 🚨 5.2. Tópico de Alertas Críticas: `smartcare/v1/{device_id}/alerts`
```json
{
  "alert_id": "550e8400-e29b-41d4-a716-446655440000",
  "device_id": "dev-unsa-001",
  "alert_type": "FALL_IMPACT",
  "severity": "CRITICAL",
  "timestamp": "2026-11-27T18:45:02Z",
  "location": {
    "latitude": -16.409047,
    "longitude": -71.537451
  },
  "metadata": {
    "impact_g": 3.85,
    "inactivity_duration_sec": 6,
    "description": "Impacto súbito de 3.85g seguido de inmovilidad prolongada"
  }
}
```

### 🕹️ 5.3. Tópico de Comandos: `smartcare/v1/{device_id}/commands`
```json
{
  "command_id": "9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d",
  "target_device_id": "dev-unsa-001",
  "command_type": "REQUEST_LOCATION_NOW",
  "timestamp": "2026-11-27T18:45:10Z",
  "issuer": "guardian-emerson-01"
}
```

---

## 🌿 6. Flujo de Trabajo en Git (GitFlow Simplificado)

Para evitar que dos integrantes modifiquen el mismo archivo al mismo tiempo:

1. **Ramas Principales:**
   * `main`: Código estable de producción (protegido, no se hace push directo).
   * `develop`: Rama de integración donde se unen las características probadas.
2. **Ramas de Trabajo por Integrante:**
   * `feature/modulo-1-sensor-iot`: Exclusiva de **Claudia** para el código de sensores.
   * `feature/modulo-2-cloud-comms`: Exclusiva de **Emerson** para la conexión MQTT y orquestador.
   * `feature/modulo-3-presentation-ui`: Exclusiva de **Marco** para pantallas y mapas.
3. **Reglas de Integración:**
   * Antes de hacer merge a `develop`, el código debe compilar sin errores: `flutter analyze` y `flutter test`.
   * Todo merge a `develop` se realiza mediante Pull Request (PR) con revisión de al menos un compañero.

### 📝 Estándar de Mensajes de Commit (Conventional Commits)
* `feat(modulo-1): implementa cálculo de magnitud de aceleración triaxial`
* `feat(modulo-2): agrega cliente mqtt y reconexión automática con broker hivemq`
* `feat(modulo-3): agrega mapa dinámico con marcador animado y geocerca`
* `fix(core): corrige serialización de coordenadas nulas en telemetry_dto`
* `test(contracts): añade prueba unitaria para validar esquema de alertas`

---

## 🚀 7. Instrucciones para Ejecución Local (Cero Docker)

Este proyecto es una **aplicación móvil nativa en Flutter** que interactúa directamente con los sensores de silicio del teléfono (antena GPS y acelerómetro). **NO requiere ni utiliza Docker**, evitando problemas de virtualización de emuladores, controladores USB y pérdida de rendimiento gráfico.

### Prerrequisitos
* Flutter SDK $\ge$ 3.19.0
* Dart SDK $\ge$ 3.3.0
* Android Studio o VS Code con extensiones oficiales de Flutter
* Dispositivo móvil Android físico con depuración USB activada (recomendado para Claudia) o Emulador de Android.

### Pasos de Instalación Rápida
```bash
# 1. Clonar el repositorio oficial
git clone https://github.com/MendozaEmerson/Smart-Tracker.git
cd Smart-Tracker/smart_tracker_care

# 2. Obtener todas las dependencias declaradas
flutter pub get

# 3. Cambiarse a la rama asignada antes de programar
# Claudia: git checkout feature/modulo-1-sensor-iot
# Emerson: git checkout feature/modulo-2-cloud-comms
# Marco:   git checkout feature/modulo-3-presentation-ui

# 4. Ejecutar pruebas unitarias de contratos
flutter test

# 5. Iniciar la aplicación en el móvil o emulador
flutter run
```

---

## 🏗️ 8. Paradigma Arquitectónico y Manejo de Estados (Event-Driven Reactive con BLoC)

El proyecto adopta una **Arquitectura Reactiva Guiada por Eventos (Event-Driven)** basada en el patrón **BLoC (Business Logic Component)** y el mediador central del **SSD**:

1. **Flujo Unidireccional de Datos (UDF):**
   * Los sensores y las acciones del usuario emiten **Eventos** inmutables.
   * El `AppOrchestrator` procesa los eventos y los transforma en **Estados** tipados.
   * La interfaz de usuario (`presentation/`) se suscribe a los estados mediante `StreamBuilder` reactivos, asegurando que la pantalla nunca se congele y corra siempre a 60 FPS fluidos.
2. **Aislamiento de Hilos (Asincronía Total):**
   * El procesamiento matemático de la acelerometría y el cliente MQTT corren de forma totalmente desacoplada del hilo principal de renderizado (`UI Thread`), garantizando que si la red se degrada, la interfaz siga respondiendo instantáneamente a los toques del usuario.

---

## 🛡️ 9. Resiliencia ante Caídas de Red (Estrategia Offline-First)

Para garantizar la seguridad de la persona vulnerable en zonas con señal inestable en Arequipa o interiores de viviendas, el sistema implementa 3 mecanismos de tolerancia a fallos:

1. **Patrón Store & Forward (Cola Local de Alertas de Emergencia):**
   * Si ocurre una caída o pulsación de pánico en un lugar sin cobertura Wi-Fi ni 4G, el Módulo 2 **NO descarta la alerta**.
   * La alerta se encola en almacenamiento local con su marca de tiempo exacta y las coordenadas GPS satelitales (el satélite GPS funciona sin internet).
   * En cuanto el dispositivo recupera señal, la cola se vacía automáticamente despachando la alerta acumulada al broker en la nube.
2. **Reconexión Silenciosa con Exponential Backoff:**
   * Si se pierde la conexión con el broker, el Módulo 2 ejecuta reintentos automáticos en segundo plano espaciados exponencialmente ($2s, 4s, 8s, 16s...$), sin recalentar la CPU ni agotar la batería.
3. **Interfaz No Bloqueante (Graceful Degradation):**
   * La app nunca muestra diálogos de error que bloqueen la pantalla.
   * Si la red se cae, el Módulo 3 mantiene en pantalla el mapa con la **última posición conocida** en caché y enciende un chip sutil en la barra superior:
     * 🟢 **Online** (Conectado al Broker Cloud)
     * 🟡 **Reconectando...** (Buscando enlace en segundo plano)
     * 🔴 **Modo Offline Activo** (Operando con sensores locales)

---

## ☁️ 10. Infraestructura Cloud Gratuita (Broker MQTT en la Nube)

El proyecto utiliza un servicio de broker en la nube **100% gratuito, público y sin costo de servidor**:

* **Proveedor:** HiveMQ Public Broker
* **Host:** `broker.hivemq.com`
* **Puerto TCP:** `1883` (Sin autenticación requerida)
* **Namespace Aislado de Tópicos:**
  * `unsa/mendoza/smartcare/v1/telemetry`
  * `unsa/mendoza/smartcare/v1/alerts`
  * `unsa/mendoza/smartcare/v1/commands`
* **Auditoría en Vivo para la Sustentación:**  
  Durante la exposición ante el docente, el equipo puede abrir la consola web pública [HiveMQ Web Client](http://www.hivemq.com/demos/websocket-client/) en la laptop, suscribirse a `unsa/mendoza/smartcare/v1/#` y mostrar en pantalla gigante cómo los paquetes JSON emitidos por el teléfono móvil llegan al instante a la nube en tiempo real.

