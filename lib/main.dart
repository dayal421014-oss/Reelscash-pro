import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReelsCashProApp());
}

class ReelsCashProApp extends StatelessWidget {
  const ReelsCashProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReelsCash Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _coins = 0;
  int _watchedSeconds = 0;
  bool _rewardClaimedForCurrent = false;
  late VideoPlayerController _controller;
  Timer? _timer;

  final List<String> _sampleVideos = [
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ];
  int _videoIndex = 0;

  @override
  void initState() {
    super.initState();
    _initVideo(_sampleVideos[_videoIndex]);
    _startRewardTimer();
  }

  Future<void> _initVideo(String url) async {
    _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    await _controller.initialize();
    _controller.setLooping(true);
    _controller.play();
    if (mounted) setState(() {});
  }

  void _startRewardTimer() {
    _timer?.cancel();
    _watchedSeconds = 0;
    _rewardClaimedForCurrent = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_controller.value.isInitialized && _controller.value.isPlaying) {
        setState(() {
          _watchedSeconds++;
        });
        if (_watchedSeconds >= 10 && !_rewardClaimedForCurrent) {
          setState(() {
            _rewardClaimedForCurrent = true;
            _coins += 10;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('+10 Coins added to Wallet!')),
          );
        }
      }
    });
  }

  Future<void> _nextVideo() async {
    await _controller.dispose();
    _videoIndex = (_videoIndex + 1) % _sampleVideos.length;
    await _initVideo(_sampleVideos[_videoIndex]);
    _startRewardTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _buildWatchTab() {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: _controller.value.isInitialized
                ? AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  )
                : const CircularProgressIndicator(),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Colors.black87,
          child: Column(
            children: [
              Text(
                'Watch Time: $_watchedSeconds s  |  Coins: $_coins',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _nextVideo,
                icon: const Icon(Icons.skip_next),
                label: const Text('Next Video'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWalletTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_balance_wallet, size: 64, color: Colors.deepPurple),
            const SizedBox(height: 12),
            const Text('Available Balance', style: TextStyle(fontSize: 18)),
            Text(
              '$_coins Coins',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _coins >= 50
                  ? () {
                      setState(() {
                        _coins -= 50;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Withdrawal request submitted (Pending Admin review)')),
                      );
                    }
                  : null,
              child: const Text('Withdraw 50 Coins (Min 50)'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ReelsCash Pro')),
      body: _selectedIndex == 0 ? _buildWatchTab() : _buildWalletTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.play_circle), label: 'Watch & Earn'),
          NavigationDestination(icon: Icon(Icons.wallet), label: 'Wallet'),
        ],
      ),
    );
  }
}
