import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:health/health.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../data/camera_input.dart';
import '../domain/health_read.dart';
import '../domain/health_settings.dart';
import '../domain/movement.dart';

class LiveScreen extends StatelessWidget {
  const LiveScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Live device tools')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Optional device preview • local only', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const Text('Use only the permissions you choose. These tools never change quest rewards. Measurements are not medical advice; the regular offline quests work without any sensors.'),
      const SizedBox(height: 16),
      for (final entry in const [
        ('Workout movement tracking', 'Experimental camera movement cycles, not form verification.', '/live/workout', Icons.fitness_center),
        ('Food photo log', 'Capture a photo and add your own description in this session.', '/live/food', Icons.restaurant_outlined),
        ('Body assessment & BMI', 'Check camera framing; enter measured height and weight.', '/live/body', Icons.accessibility_new),
        ('Phone motion sensors', 'Foreground accelerometer and gyroscope readings.', '/live/motion', Icons.sensors),
        ('Health Connect records', 'Optional read-only records from authorized sources.', '/live/health', Icons.favorite_outline),
      ]) Card(child: ListTile(leading: Icon(entry.$4), title: Text(entry.$1), subtitle: Text(entry.$2), trailing: const Icon(Icons.chevron_right), onTap: () => context.push(entry.$3))),
    ]),
  );
}

enum LiveCameraMode { workout, food, body }

class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({required this.mode, super.key});
  final LiveCameraMode mode;
  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  PoseDetector? _detector;
  Future<void>? _frame, _closing;
  int _generation = 0;
  bool _opening = false, _photoBusy = false, _active = true;
  bool _leftSide = true, _elbow = true;
  final _counter = MovementCounter();
  DateTime? _lastFrame;
  double? _angle, _bmi;
  int _visible = 0;
  String _status = 'Camera is off. Choose Start camera to grant access.';
  final _height = TextEditingController(), _weight = TextEditingController(), _foodName = TextEditingController();
  final List<({Uint8List image, String name})> _photos = [];
  bool get _food => widget.mode == LiveCameraMode.food;
  bool get _body => widget.mode == LiveCameraMode.body;

  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The OS permission dialog can temporarily make the app inactive. While
    // opening, allow the permission request to finish but never start a stream
    // after the app has actually gone into the background.
    _active = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached || state == AppLifecycleState.hidden || (state == AppLifecycleState.inactive && !_opening)) {
      unawaited(_stop());
      if (mounted) setState(() { _photos.clear(); _foodName.clear(); });
    }
  }

  Future<void> _start() async {
    if (_opening || _camera != null || _closing != null) return;
    final token = ++_generation;
    setState(() { _opening = true; _status = 'Opening camera…'; });
    CameraController? candidate;
    PoseDetector? detector;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('No camera available');
      if (!mounted || token != _generation) return;
      final preferred = _food ? CameraLensDirection.back : CameraLensDirection.front;
      final description = cameras.firstWhere((c) => c.lensDirection == preferred, orElse: () => cameras.first);
      final controller = CameraController(description, ResolutionPreset.medium, enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888);
      candidate = controller;
      await controller.initialize();
      if (!mounted || token != _generation || !_active) return;
      if (!_food) detector = PoseDetector(options: PoseDetectorOptions(mode: PoseDetectionMode.stream, model: PoseDetectionModel.base));
      _camera = controller;
      _detector = detector;
      candidate = null;
      detector = null;
      if (!_food) {
        await controller.startImageStream((image) {
          if (!mounted || token != _generation || !_active || _frame != null) return;
          final now = DateTime.now();
          if (_lastFrame != null && now.difference(_lastFrame!) < const Duration(milliseconds: 150)) return;
          _lastFrame = now;
          _frame = _readFrame(image, controller, token).whenComplete(() => _frame = null);
        });
      }
      if (mounted && token == _generation) setState(() => _status = _food ? 'Camera ready. Capture a photo when you choose.' : 'Camera ready. Keep the required joints in view.');
    } on CameraException catch (e) {
      await _stop();
      if (mounted) setState(() => _status = e.code.contains('Access') ? 'Camera permission denied. Allow it in system settings if you want to use this tool.' : 'Camera unavailable. Try again or return to offline play.');
    } catch (_) {
      await _stop();
      if (mounted) setState(() => _status = 'Camera or pose tracker unavailable. No reading was accepted.');
    } finally {
      if (candidate != null) { try { await candidate.dispose(); } catch (_) {} }
      if (detector != null) { try { await detector.close(); } catch (_) {} }
      if (mounted) setState(() { _opening = false; if (token == _generation && _camera == null && _status == 'Opening camera…') _status = 'Camera stopped while waiting for permission. Start again when ready.'; });
    }
  }

  Landmark2D? _landmark(Pose pose, PoseLandmarkType type) {
    final item = pose.landmarks[type];
    return item == null ? null : Landmark2D(item.x, item.y, item.likelihood);
  }

  Future<void> _readFrame(CameraImage image, CameraController controller, int token) async {
    try {
      final input = cameraInput(image, controller);
      final detector = _detector;
      if (input == null || detector == null) {
        _counter.disarm();
        if (mounted && token == _generation) setState(() { _angle = null; _visible = 0; _status = 'Tracking paused: unsupported frame format.'; });
        return;
      }
      final poses = await detector.processImage(input);
      if (!mounted || token != _generation || !_active) return;
      final pose = poses.length == 1 ? poses.first : null;
      final framingTypes = [PoseLandmarkType.nose, PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder, PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, PoseLandmarkType.leftKnee, PoseLandmarkType.rightKnee, PoseLandmarkType.leftAnkle, PoseLandmarkType.rightAnkle];
      final visible = pose == null ? 0 : framingTypes.where((type) => _landmark(pose, type)?.visible == true).length;
      final types = _elbow
          ? (_leftSide ? [PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist] : [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist])
          : (_leftSide ? [PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle] : [PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle]);
      final points = pose == null ? <Landmark2D?>[] : types.map((type) => _landmark(pose, type)).toList();
      final angle = points.length == 3 && points.every((point) => point != null) ? jointAngle(points[0]!, points[1]!, points[2]!) : null;
      if (!_body) _counter.observe(angle, DateTime.now());
      setState(() {
        _visible = visible;
        _angle = angle;
        _status = _body ? (visible == framingTypes.length ? 'Framing detected: major landmarks visible. This is not a posture or health diagnosis.' : 'Frame your whole body if comfortable. Some landmarks are missing or uncertain.') : (angle == null ? 'Tracking paused: selected joints are missing or uncertain.' : 'Selected joint visible. Cycle count is an experimental motion estimate.');
      });
    } catch (_) {
      _counter.disarm();
      if (mounted && token == _generation) setState(() { _angle = null; _visible = 0; _status = 'Tracking unavailable. No movement was counted.'; });
    }
  }

  Future<void> _stop({bool update = true}) async {
    ++_generation;
    final existing = _closing;
    if (existing != null) { await existing; return; }
    final controller = _camera;
    final detector = _detector;
    _camera = null; _detector = null;
    _counter.disarm(); _lastFrame = null; _angle = null; _visible = 0;
    if (update && mounted) setState(() => _status = 'Camera stopped. Start again when ready.');
    final task = () async {
      if (controller != null) {
        try { if (controller.value.isStreamingImages) await controller.stopImageStream(); } catch (_) {}
        try { await controller.dispose(); } catch (_) {}
      }
      try { await _frame; } catch (_) {}
      if (detector != null) { try { await detector.close(); } catch (_) {} }
    }();
    _closing = task;
    await task;
    _closing = null;
    if (update && mounted) setState(() {});
  }

  Future<void> _captureFood() async {
    final controller = _camera;
    if (controller == null || _photoBusy || _photos.length >= 6 || !_active) return;
    final token = _generation;
    setState(() => _photoBusy = true);
    XFile? photo;
    try {
      photo = await controller.takePicture();
      final bytes = await photo.readAsBytes();
      if (!mounted || token != _generation || !_active) return;
      final name = _foodName.text.trim();
      setState(() { _photos.add((image: bytes, name: name.isEmpty ? 'Unlabeled meal' : name)); _foodName.clear(); });
    } catch (_) {
      if (mounted) setState(() => _status = 'Photo not captured. Try again.');
    } finally {
      if (photo != null) {
        try { await File(photo.path).delete(); } catch (_) {
          if (mounted) setState(() => _status = 'Temporary photo cleanup could not be confirmed. Clear app cache in settings.');
        }
      }
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_stop(update: false));
    _photos.clear(); _height.dispose(); _weight.dispose(); _foodName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _camera;
    final title = _food ? 'Food photo log' : _body ? 'Body assessment & BMI' : 'Workout movement tracking';
    return Scaffold(appBar: AppBar(title: Text(title)), body: ListView(padding: const EdgeInsets.all(20), children: [
      Text(_food ? 'Session-only photo log. Label the photo yourself; no automatic calorie estimate.' : _body ? 'Live body framing only. The camera cannot weigh you or calculate BMI from appearance.' : 'Experimental movement tracking. Counts are estimates, not proof of correct form or safety. Stop if uncomfortable, skip or choose recovery anytime.'),
      const SizedBox(height: 14),
      if (controller != null && controller.value.isInitialized) AspectRatio(aspectRatio: 3/4, child: ClipRect(child: CameraPreview(controller))) else const AspectRatio(aspectRatio: 3/4, child: Card(child: Center(child: Icon(Icons.camera_alt_outlined, size: 60)))),
      Text(_status, semanticsLabel: _status),
      const SizedBox(height: 10),
      FilledButton(onPressed: _opening || _closing != null ? null : controller == null ? _start : _stop, child: Text(controller == null ? 'Start camera' : 'Stop camera')),
      if (!_food && !_body) ...[
        SwitchListTile(title: const Text('Track elbow instead of knee'), value: _elbow, onChanged: (v) => setState(() { _elbow = v; _counter.reset(); _angle = null; })),
        SwitchListTile(title: const Text('Track left side'), value: _leftSide, onChanged: (v) => setState(() { _leftSide = v; _counter.reset(); _angle = null; })),
        Text('Movement cycles: ${_counter.count}', style: Theme.of(context).textTheme.headlineSmall),
        Text('Approximate joint angle: ${_angle == null ? 'Unavailable' : '${_angle!.round()}°'}'),
        OutlinedButton(onPressed: () => setState(_counter.reset), child: const Text('Reset movement count')),
      ],
      if (_body) ...[
        Text('Framing landmarks: $_visible / 9'),
        const SizedBox(height: 20),
        const Text('BMI from measured values (adult)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const Text('Enter height measured with a tape and weight measured on a scale. BMI does not measure body fat or diagnose health.'),
        TextField(controller: _height, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Measured height (cm)')),
        TextField(controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Measured weight (kg)')),
        FilledButton(onPressed: () => setState(() => _bmi = calculateBmi(double.tryParse(_weight.text.trim()), double.tryParse(_height.text.trim()))), child: const Text('Calculate BMI')),
        Text(_bmi == null ? 'Enter positive numeric measurements.' : 'BMI: ${_bmi!.toStringAsFixed(1)} kg/m² (calculated, not camera-measured)'),
        OutlinedButton(onPressed: () => setState(() { _height.clear(); _weight.clear(); _bmi = null; }), child: const Text('Clear measurements')),
      ],
      if (_food) ...[
        TextField(controller: _foodName, maxLength: 100, decoration: const InputDecoration(labelText: 'Meal description (optional)')),
        FilledButton(onPressed: controller == null || _photoBusy || _photos.length >= 6 ? null : _captureFood, child: const Text('Capture and add photo')),
        const Text('Up to 6 photos. Cleared when leaving this screen or backgrounding the app.'),
        for (final (index, entry) in _photos.indexed) Card(child: Column(children: [Image.memory(entry.image, height: 160, fit: BoxFit.contain), ListTile(title: Text(entry.name), trailing: IconButton(tooltip: 'Delete photo', icon: const Icon(Icons.delete_outline), onPressed: () => setState(() => _photos.removeAt(index))))])),
        OutlinedButton(onPressed: _photos.isEmpty ? null : () => setState(_photos.clear), child: const Text('Clear all session photos')),
      ],
    ]));
  }
}

class MotionScreen extends StatefulWidget {
  const MotionScreen({super.key});
  @override
  State<MotionScreen> createState() => _MotionScreenState();
}
class _MotionScreenState extends State<MotionScreen> with WidgetsBindingObserver {
  StreamSubscription<AccelerometerEvent>? _accel;
  StreamSubscription<GyroscopeEvent>? _gyro;
  AccelerometerEvent? _a;
  GyroscopeEvent? _g;
  bool _running = false;
  String _aStatus = 'Not started', _gStatus = 'Not started';
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  void _start() {
    if (_running) return;
    setState(() { _running = true; _aStatus = _gStatus = 'Waiting for sensor readings'; });
    _accel = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((e) { if (mounted && _running) setState(() { _a = e; _aStatus = 'Live'; }); }, onError: (Object e) { if (mounted && _running) setState(() { _a = null; _aStatus = 'Accelerometer unavailable'; }); });
    _gyro = gyroscopeEventStream(samplingPeriod: SensorInterval.uiInterval).listen((e) { if (mounted && _running) setState(() { _g = e; _gStatus = 'Live'; }); }, onError: (Object e) { if (mounted && _running) setState(() { _g = null; _gStatus = 'Gyroscope unavailable'; }); });
  }
  void _stop({bool update = true}) {
    _running = false;
    unawaited(_accel?.cancel()); unawaited(_gyro?.cancel()); _accel = null; _gyro = null; _a = null; _g = null;
    if (update && mounted) setState(() { _aStatus = _gStatus = 'Stopped'; });
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) { if (state != AppLifecycleState.resumed) _stop(); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); _stop(update: false); super.dispose(); }
  String _xyz(double x, double y, double z) => 'X ${x.toStringAsFixed(2)}   Y ${y.toStringAsFixed(2)}   Z ${z.toStringAsFixed(2)}';
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Phone motion sensors')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Foreground phone motion only. Accelerometer readings include gravity and can fluctuate at rest. Tap Stop sensors to stop live readings. These sensors do not measure heart rate, oxygen, blood pressure, calories or exercise quality.'),
    FilledButton(onPressed: _running ? _stop : _start, child: Text(_running ? 'Stop sensors' : 'Start sensors')),
    Card(child: ListTile(title: const Text('Accelerometer • m/s²'), subtitle: Text(_a == null ? _aStatus : _xyz(_a!.x, _a!.y, _a!.z)))),
    Card(child: ListTile(title: const Text('Gyroscope • rad/s'), subtitle: Text(_g == null ? _gStatus : _xyz(_g!.x, _g!.y, _g!.z)))),
  ]));
}

class HealthRecordsScreen extends StatefulWidget {
  const HealthRecordsScreen({super.key});
  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}
class _HealthRecordsScreenState extends State<HealthRecordsScreen> with WidgetsBindingObserver {
  final _health = Health();
  static const _types = <String, HealthDataType>{'Steps (latest record)': HealthDataType.STEPS, 'Heart rate': HealthDataType.HEART_RATE, 'Oxygen saturation': HealthDataType.BLOOD_OXYGEN, 'Systolic blood pressure': HealthDataType.BLOOD_PRESSURE_SYSTOLIC, 'Diastolic blood pressure': HealthDataType.BLOOD_PRESSURE_DIASTOLIC, 'Sleep session': HealthDataType.SLEEP_SESSION, 'Active energy (latest source estimate)': HealthDataType.ACTIVE_ENERGY_BURNED};
  String _selection = _types.keys.first;
  HealthDataPoint? _record;
  String _status = 'Not connected. Manage access in Android, then read a record.';
  bool _busy = false;
  bool _openingSettings = false;
  bool _settingsDeparture = false;
  bool _settingsVisitPending = false;
  bool _refreshingPermission = false;
  bool _restartRequired = false;
  int _generation = 0;
  static const _settings = MethodChannel('dev.monarchprotocol/health_access');
  bool get _foreground => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      if (_settingsVisitPending && _settingsDeparture && !_openingSettings) {
        unawaited(_refreshPermission());
      }
      return;
    }
    if (_settingsVisitPending && (state == AppLifecycleState.paused || state == AppLifecycleState.hidden)) _settingsDeparture = true;
    if (state != AppLifecycleState.resumed) {
      // Never keep a record visible after leaving the app. A pending read
      // remains busy until its bounded native operation settles, but is stale.
      setState(() {
        _record = null;
        if (_refreshingPermission) ++_generation;
        if (_busy) {
          ++_generation;
          _status = 'Read interrupted. Return to Arise and select Read latest record again.';
        }
      });
    }
  }
  Future<void> _openPermissions({bool systemSettingsOnly = false}) async {
    if (_busy || _openingSettings || _refreshingPermission || _restartRequired || !Platform.isAndroid || !_foreground) return;
    setState(() {
      _openingSettings = true;
      _settingsVisitPending = true;
      _settingsDeparture = false;
      _record = null;
      _status = 'Manage only the access you choose in Android. Return to Arise and tap Read latest record.';
    });
    try {
      Future<String?> launch(String method) =>
          _settings.invokeMethod<String>(method).timeout(const Duration(seconds: 5));
      final target = systemSettingsOnly
          ? await launch('openAndroidSettings')
          : await openHealthSettingsWithFallback(
              openHealth: () => launch('openPermissions'),
              openSystem: () => launch('openAndroidSettings'),
              waitForDeparture: () => Future<void>.delayed(const Duration(milliseconds: 1500)),
              stillForegroundWithoutDeparture: () => mounted && _foreground && !_settingsDeparture,
            );
      if (!mounted) return;
      if (target != 'health' && target != 'system' && !_settingsDeparture) _settingsVisitPending = false;
      setState(() => _status = healthSettingsStatus(target));
    } catch (_) {
      if (mounted) {
        setState(() {
          if (!_settingsDeparture) _settingsVisitPending = false;
          _status = healthSettingsStatus(null);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _openingSettings = false);
        if (_settingsDeparture && _foreground) {
          unawaited(_refreshPermission());
        }
      }
    }
  }

  Future<void> _refreshPermission() async {
    if (!_settingsVisitPending || !_settingsDeparture || !_foreground ||
        !mounted || _busy || _openingSettings || _refreshingPermission || _restartRequired) {
      return;
    }
    _settingsVisitPending = false;
    final token = ++_generation;
    final type = _types[_selection]!;
    setState(() {
      _refreshingPermission = true;
      _record = null;
      _status = 'Checking selected read permission…';
    });
    final result = await refreshHealthPermission(
      available: () async {
        await _health.configure();
        return _health.isHealthConnectAvailable();
      },
      hasPermission: () async => await _health.hasPermissions([type], permissions: [HealthDataAccess.READ]) == true,
      isCurrentForeground: () => mounted && token == _generation && _foreground,
    );
    if (!mounted) return;
    setState(() {
      _refreshingPermission = false;
      if (result == HealthPermissionStatus.timedOut) _restartRequired = true;
      if (token != _generation && !_restartRequired) {
        _status = 'Permission check interrupted. Manage access or select Read latest record again.';
        return;
      }
      _status = switch (result) {
        HealthPermissionStatus.granted => 'Read permission granted for the selected type. Tap Read latest record when ready.',
        HealthPermissionStatus.denied => 'Read permission not granted for the selected type. No data loaded.',
        HealthPermissionStatus.unavailable => 'Could not check Health Connect access. Use Android Settings or try a manual read.',
        HealthPermissionStatus.interrupted => 'Permission check interrupted. No data loaded.',
        HealthPermissionStatus.timedOut => 'Permission check timed out. Close and relaunch Arise before retrying.',
      };
    });
  }

  Future<void> _read() async {
    if (_busy || _openingSettings || _refreshingPermission || _restartRequired || !Platform.isAndroid || !_foreground) return;
    final token = ++_generation;
    final type = _types[_selection]!;
    setState(() { _busy = true; _record = null; _status = 'Checking Health Connect…'; });
    try {
      final result = await readGrantedHealthRecord<HealthDataPoint>(
        available: () async {
          await _health.configure();
          return _health.isHealthConnectAvailable();
        },
        hasPermission: () async => await _health.hasPermissions([type], permissions: [HealthDataAccess.READ]) == true,
        isForeground: () => _foreground,
        isCurrent: () => mounted && token == _generation,
        onStage: (stage) {
          if (!mounted || token != _generation) return;
          setState(() {
            _status = switch (stage) {
              HealthReadStage.availability => 'Checking Health Connect availability.',
              HealthReadStage.permissionCheck => 'Checking read permission.',
              HealthReadStage.recordRead => 'Reading authorized historical records.',
            };
          });
        },
        readRecord: () async {
          final now = DateTime.now();
          final records = await _health.getHealthDataFromTypes(types: [type], startTime: now.subtract(const Duration(days: 7)), endTime: now, limit: 1);
          return records.isEmpty ? null : records.first;
        },
      );
      if (!mounted || token != _generation) return;
      setState(() {
        _record = result.outcome == HealthReadOutcome.record ? result.value : null;
        _restartRequired = result.outcome == HealthReadOutcome.timedOut;
        _status = switch (result.outcome) {
          HealthReadOutcome.unavailable => 'Health Connect unavailable on this device.',
          HealthReadOutcome.denied => 'Read permission not granted. No data loaded. Manage access in Android, then tap Read latest record if you choose.',
          HealthReadOutcome.interrupted => 'Read interrupted. Return to Arise and select Read latest record again.',
          HealthReadOutcome.empty => 'No accessible record in the last seven days. Do not interpret missing data as zero. Health Connect may need time or a compatible source to record activity.',
          HealthReadOutcome.record => 'Historical source record - not live or verified by Arise.',
          HealthReadOutcome.cancelled => 'Read interrupted. No value has been loaded.',
          HealthReadOutcome.timedOut => 'Health Connect timed out (${_stageName(result.stage)}). No value loaded. Close and relaunch Arise before retrying.',
        };
      });
    } catch (_) {
      if (mounted && token == _generation) setState(() { _record = null; _status = 'Read unavailable or denied. No value has been substituted.'; });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  String _stageName(HealthReadStage? stage) => switch (stage) {
    HealthReadStage.availability => 'availability',
    HealthReadStage.permissionCheck => 'permission check',
    HealthReadStage.recordRead => 'record read',
    null => 'unknown stage',
  };
  @override
  void dispose() {
    ++_generation;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final record = _record;
    final reading = record?.value;
    return Scaffold(appBar: AppBar(title: const Text('Health Connect records')), body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Optional read-only historical records. A phone alone cannot reliably measure blood pressure or oxygen. A compatible source must first supply those records. No medication, diagnosis, or workout-safety decision is provided.'),
      if (!Platform.isAndroid) const Text('Apple Health integration remains disabled in this Android-first candidate; camera and motion paths are preserved for future iOS device validation.') else ...[
        DropdownButton<String>(isExpanded: true, value: _selection, items: _types.keys.map((name) => DropdownMenuItem(value: name, child: Text(name))).toList(), onChanged: _busy || _openingSettings || _refreshingPermission || _restartRequired ? null : (value) => setState(() { if(value != null) _selection = value; _record = null; _status = 'Manage access for this record type or read if already granted.'; })),
        OutlinedButton(onPressed: _busy || _openingSettings || _refreshingPermission || _restartRequired ? null : () => _openPermissions(), child: const Text('Manage Health Connect access')),
        OutlinedButton(onPressed: _busy || _openingSettings || _refreshingPermission || _restartRequired ? null : () => _openPermissions(systemSettingsOnly: true), child: const Text('Open Android Settings')),
        FilledButton(onPressed: _busy || _openingSettings || _refreshingPermission || _restartRequired ? null : _read, child: Text(_busy ? 'Checking records…' : _restartRequired ? 'Relaunch required' : 'Read latest record')),
        Semantics(container: true, liveRegion: true, child: Text(_status)),
        if (record != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(reading is NumericHealthValue ? '${reading.numericValue} ${record.unit.name}' : 'Record available (not a numeric measurement)'),
          Text('Source: ${record.sourceName.isEmpty ? record.sourceId : record.sourceName}'),
          Text('Recorded: ${record.dateFrom.toLocal()} – ${record.dateTo.toLocal()}'),
          Text('Recording method: ${record.recordingMethod.name}'),
          const Text('Historical: may be delayed, estimated or manually logged.'),
        ]))),
        OutlinedButton(onPressed: _busy || record == null ? null : () => setState(() { _record = null; _status = 'Display cleared.'; }), child: const Text('Clear displayed record')),
        const Text('Revoke access in Android Settings → Health Connect → App permissions.'),
      ],
    ]));
  }
}
