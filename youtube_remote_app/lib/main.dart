import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]).then((_) => runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF0F0F0),
            primaryColor: const Color(0xFF212121),
            cardColor: const Color(0xFFFFFFFF),
            iconTheme: const IconThemeData(color: Color(0xFF212121)),
            dividerColor: const Color(0xFFE0E0E0),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFD32F2F),
              secondary: Color(0xFF424242),
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            primaryColor: const Color(0xFFE0E0E0),
            cardColor: const Color(0xFF1E1E1E),
            iconTheme: const IconThemeData(color: Color(0xFFE0E0E0)),
            dividerColor: const Color(0xFF333333),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFEF5350),
              secondary: Color(0xFFBDBDBD),
            ),
            useMaterial3: true,
          ),
          home: const PinEntryScreen(),
        );
      },
    );
  }
}

// =========================================================================
// 📱 MÀN HÌNH 1: NHẬP MÃ PIN (Giữ nguyên)
// =========================================================================
class PinEntryScreen extends StatefulWidget {
  const PinEntryScreen({super.key});
  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  final String serverUrl = 'wss://youtube-remote-server.fly.dev';
  String _pinCode = "";
  bool _isConnecting = false;
  String _errorMessage = "";
  late WebSocketChannel _channel;
  late Stream _broadcastStream;

  void _onKeyPress(String value) {
    HapticFeedback.lightImpact();
    setState(() {
      _errorMessage = "";
      if (value == "DEL") {
        if (_pinCode.isNotEmpty)
          _pinCode = _pinCode.substring(0, _pinCode.length - 1);
      } else if (_pinCode.length < 4) {
        _pinCode += value;
        if (_pinCode.length == 4) _connectAndJoinRoom();
      }
    });
  }

  void _connectAndJoinRoom() {
    setState(() => _isConnecting = true);
    try {
      _channel = WebSocketChannel.connect(Uri.parse(serverUrl));
      _broadcastStream = _channel.stream.asBroadcastStream();
      _channel.sink.add(jsonEncode({'type': 'JOIN_ROOM', 'code': _pinCode}));
      _broadcastStream.listen(
        (msg) {
          final data = jsonDecode(msg.toString());
          if (data['type'] == 'JOIN_SUCCESS') {
            _channel.sink.add(jsonEncode({'type': 'PARTNER_CONNECTED'}));
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => RemoteScreen(
                  serverUrl: serverUrl,
                  pinCode: _pinCode,
                  initialChannel: _channel,
                  initialStream: _broadcastStream,
                ),
              ),
            );
          } else if (data['type'] == 'JOIN_ERROR' ||
              data['type'] == 'ROOM_FULL') {
            setState(() {
              _errorMessage = "Mã sai hoặc phòng đầy!";
              _pinCode = "";
              _isConnecting = false;
            });
            _channel.sink.close();
          }
        },
        onError: (err) => setState(() {
          _errorMessage = "Lỗi kết nối Server.";
          _isConnecting = false;
          _pinCode = "";
        }),
      );
    } catch (e) {
      setState(() {
        _errorMessage = "Lỗi mạng.";
        _isConnecting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.tv_rounded, size: 60, color: theme.colorScheme.primary),
            const SizedBox(height: 20),
            Text(
              "YT REMOTE",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: theme.primaryColor,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 50,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _pinCode.length > index
                          ? theme.colorScheme.primary
                          : theme.dividerColor,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _pinCode.length > index ? _pinCode[index] : "",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 30,
              child: _errorMessage.isNotEmpty
                  ? Text(
                      _errorMessage,
                      style: const TextStyle(color: Colors.red),
                    )
                  : _isConnecting
                  ? const CircularProgressIndicator()
                  : null,
            ),
            const SizedBox(height: 20),
            _buildKeyboard(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyboard() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40),
    child: Column(
      children:
          [
                ["1", "2", "3"],
                ["4", "5", "6"],
                ["7", "8", "9"],
                ["", "0", "DEL"],
              ]
              .map(
                (row) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: row
                      .map(
                        (key) => key.isEmpty
                            ? const SizedBox(width: 70, height: 70)
                            : IconButton(
                                onPressed: () => _onKeyPress(key),
                                icon: Container(
                                  width: 65,
                                  height: 65,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Theme.of(context).cardColor,
                                    border: Border.all(
                                      color: Theme.of(context).dividerColor,
                                    ),
                                  ),
                                  child: key == "DEL"
                                      ? Icon(
                                          Icons.backspace_outlined,
                                          color: Theme.of(context).primaryColor,
                                        )
                                      : Text(
                                          key,
                                          style: TextStyle(
                                            fontSize: 24,
                                            color: Theme.of(
                                              context,
                                            ).primaryColor,
                                          ),
                                        ),
                                ),
                              ),
                      )
                      .toList(),
                ),
              )
              .toList(),
    ),
  );
}

// =========================================================================
// 🎮 MÀN HÌNH 2: GIAO DIỆN (FIX LỖI ĐỨNG HÌNH KHI RELOAD)
// =========================================================================
class RemoteScreen extends StatefulWidget {
  final String serverUrl;
  final String pinCode;
  final WebSocketChannel initialChannel;
  final Stream initialStream;

  const RemoteScreen({
    super.key,
    required this.serverUrl,
    required this.pinCode,
    required this.initialChannel,
    required this.initialStream,
  });
  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  late WebSocketChannel _activeChannel;
  late Stream _activeStream;

  // Trạng thái mạng
  bool _isReconnecting = false; // Rớt mạng từ phía điện thoại
  bool _isPartnerDisconnected =
      false; // Rớt mạng từ phía Máy tính (Reload trang)

  int _volume = 0;
  bool _isAdShowing = false;
  String _adText = "";
  bool _canSkip = false;
  bool _isMuted = false;
  String _videoTitle = "Đang tải...";
  String _videoId = "";
  double _currentTime = 0.0;
  double _duration = 1.0;
  bool _isDraggingSlider = false;

  @override
  void initState() {
    super.initState();
    _activeChannel = widget.initialChannel;
    _activeStream = widget.initialStream;
    _listenToYouTubeState();
  }

  void _listenToYouTubeState() {
    _activeStream.listen(
      (msg) {
        if (!mounted) return;
        try {
          final data = jsonDecode(msg.toString());

          // 🔥 FIX LỖI 2: Lắng nghe tín hiệu từ Máy tính
          if (data['type'] == 'PARTNER_DISCONNECTED') {
            setState(() => _isPartnerDisconnected = true);
          } else if (data['type'] == 'PARTNER_CONNECTED') {
            setState(() => _isPartnerDisconnected = false);
          } else if (data['type'] == 'YOUTUBE_STATE') {
            setState(() {
              _isPartnerDisconnected =
                  false; // Đảm bảo ẩn lớp kính mờ nếu có dữ liệu
              _volume = (data['volume'] as num?)?.toInt() ?? 0;
              _isAdShowing = data['isAdShowing'] == true;
              _adText = data['adTimeLeft']?.toString() ?? "";
              _canSkip = data['canSkipAd'] == true;
              _isMuted = data['isMuted'] == true;
              _videoTitle = data['videoTitle']?.toString() ?? "YouTube Video";
              _videoId = data['videoId']?.toString() ?? "";

              if (!_isDraggingSlider) {
                _currentTime = (data['currentTime'] as num?)?.toDouble() ?? 0.0;
                _duration = (data['duration'] as num?)?.toDouble() ?? 1.0;
                if (_duration == 0) _duration = 1.0;
              }
            });
          }
        } catch (e) {}
      },
      onDone: () => _attemptAutoReconnect(),
      onError: (_) => _attemptAutoReconnect(),
    );
  }

  // Tự động nối lại khi ĐIỆN THOẠI rớt mạng
  void _attemptAutoReconnect() async {
    if (!mounted || _isReconnecting) return;
    setState(() => _isReconnecting = true);
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    try {
      final newChannel = WebSocketChannel.connect(Uri.parse(widget.serverUrl));
      final newStream = newChannel.stream.asBroadcastStream();
      newChannel.sink.add(
        jsonEncode({'type': 'JOIN_ROOM', 'code': widget.pinCode}),
      );

      newStream.listen(
        (msg) {
          final data = jsonDecode(msg.toString());
          if (data['type'] == 'JOIN_SUCCESS') {
            newChannel.sink.add(jsonEncode({'type': 'PARTNER_CONNECTED'}));
            setState(() {
              _activeChannel = newChannel;
              _activeStream = newStream;
              _isReconnecting = false;
            });
            _listenToYouTubeState();
          } else {
            _exitRoom();
          }
        },
        onDone: () => _attemptAutoReconnect(),
        onError: (_) => _attemptAutoReconnect(),
      );
    } catch (e) {
      _exitRoom();
    }
  }

  void _send(String cmd, [dynamic value]) {
    HapticFeedback.mediumImpact();
    final Map<String, dynamic> payload = {'type': 'COMMAND', 'command': cmd};
    if (value != null) payload['value'] = value;
    _activeChannel.sink.add(jsonEncode(payload));
  }

  void _exitRoom() {
    _send('PARTNER_DISCONNECTED');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const PinEntryScreen()),
    );
  }

  String _formatTime(double seconds) {
    int totalSec = seconds.toInt();
    return '${(totalSec ~/ 60).toString().padLeft(2, '0')}:${(totalSec % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.exit_to_app_rounded),
                        onPressed: _exitRoom,
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded),
                            onPressed: () => _send('RELOAD_YOUTUBE'),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert_rounded),
                            onSelected: (val) {
                              if (val == 'theme')
                                themeNotifier.value =
                                    themeNotifier.value == ThemeMode.dark
                                    ? ThemeMode.light
                                    : ThemeMode.dark;
                            },
                            itemBuilder: (ctx) => [
                              PopupMenuItem(
                                value: 'theme',
                                child: Row(
                                  children: [
                                    Icon(
                                      themeNotifier.value == ThemeMode.dark
                                          ? Icons.light_mode
                                          : Icons.dark_mode,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      themeNotifier.value == ThemeMode.dark
                                          ? "Chế độ Sáng"
                                          : "Chế độ Tối",
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // THÔNG TIN VIDEO
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Column(
                            children: [
                              if (_videoId.isNotEmpty)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AspectRatio(
                                    aspectRatio: 16 / 9,
                                    child: Image.network(
                                      'https://img.youtube.com/vi/$_videoId/hqdefault.jpg',
                                      fit: BoxFit.cover,
                                      errorBuilder: (ctx, err, stack) =>
                                          Container(
                                            color: theme.dividerColor,
                                            child: const Icon(
                                              Icons.video_library,
                                              size: 50,
                                              color: Colors.grey,
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 15),
                              Text(
                                _videoTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 15),

                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: theme.colorScheme.primary,
                                  inactiveTrackColor: theme.dividerColor,
                                  thumbColor: theme.colorScheme.primary,
                                  trackHeight: 4.0,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6.0,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 14.0,
                                  ),
                                ),
                                child: Slider(
                                  value: _currentTime.clamp(0.0, _duration),
                                  min: 0.0,
                                  max: _duration,
                                  onChangeStart: (_) =>
                                      setState(() => _isDraggingSlider = true),
                                  onChanged: (val) =>
                                      setState(() => _currentTime = val),
                                  onChangeEnd: (val) {
                                    setState(() => _isDraggingSlider = false);
                                    _send('SEEK_TO', val);
                                  },
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatTime(_currentTime),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.colorScheme.secondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      _formatTime(_duration),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.colorScheme.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 15),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _actionBtn(
                                    Icons.skip_previous_rounded,
                                    'PREV_VIDEO',
                                    size: 35,
                                  ),
                                  InkWell(
                                    onTap: () => _send('PLAY_PAUSE'),
                                    borderRadius: BorderRadius.circular(50),
                                    child: Container(
                                      padding: const EdgeInsets.all(15),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 45,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  _actionBtn(
                                    Icons.skip_next_rounded,
                                    'NEXT_VIDEO',
                                    size: 35,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // AD ZONE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "TÌNH TRẠNG",
                                      style: TextStyle(
                                        fontSize: 10,
                                        letterSpacing: 1,
                                        color: theme.colorScheme.secondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _isAdShowing
                                          ? "Đang phát QC: $_adText"
                                          : "Không có Quảng cáo",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: _isAdShowing
                                            ? Colors.orange
                                            : theme.primaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_isAdShowing)
                                ElevatedButton(
                                  onPressed: () => _send('SKIP_AD'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _canSkip
                                        ? const Color(0xFFFFB300)
                                        : theme.dividerColor,
                                    foregroundColor: Colors.black,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    "SKIP",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _canSkip
                                          ? Colors.black
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        // VOLUME ZONE
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _actionBtn(
                                Icons.remove_rounded,
                                'VOLUME_DOWN',
                                size: 28,
                              ),
                              Column(
                                children: [
                                  _actionBtn(
                                    _isMuted
                                        ? Icons.volume_off_rounded
                                        : Icons.volume_mute_rounded,
                                    'MUTE_UNMUTE',
                                    size: 24,
                                  ),
                                  Text(
                                    "$_volume%",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                              _actionBtn(
                                Icons.add_rounded,
                                'VOLUME_UP',
                                size: 28,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🔥 LỚP KÍNH MỜ CHỜ MÁY TÍNH RELOAD HOẶC RỚT MẠNG
          if (_isReconnecting || _isPartnerDisconnected)
            Container(
              color: theme.scaffoldBackgroundColor.withOpacity(0.9),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: theme.colorScheme.primary),
                    const SizedBox(height: 20),
                    Text(
                      _isPartnerDisconnected
                          ? "Trình duyệt đang tải lại\nVui lòng chờ trong giây lát..."
                          : "Mạng chập chờn\nĐang tự động khôi phục...",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontSize: 16,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, String cmd, {double size = 30}) {
    return IconButton(
      iconSize: size,
      color: Theme.of(context).iconTheme.color,
      icon: Icon(icon),
      onPressed: () => _send(cmd),
    );
  }
}
