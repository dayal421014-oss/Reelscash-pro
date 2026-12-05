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

class WithdrawalRequest {
  final int coins;
  final String payoutAccount;
  final String status;

  WithdrawalRequest({
    required this.coins,
    required this.payoutAccount,
    required this.status,
  });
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
  bool _isInitializing = false;
  int _videoIndex = 0;

  VideoPlayerController? _controller;
  Timer? _timer;

  final TextEditingController _payoutController = TextEditingController();
  final List<WithdrawalRequest> _requests = [];

  // Fast direct MP4 streams
  final List<String> _videos = [
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
  ];

  @override
  void initState() {
    super.initState();
    _loadVideo(0);
    _startTimer();
  }

  void _onControllerUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadVideo(int index) async {
    setState(() {
      _isInitializing = true;
      _watchedSeconds = 0;
      _rewardClaimedForCurrent = false;
    });

    final oldController = _controller;
    oldController?.removeListener(_onControllerUpdated);
    _controller = null;
    await oldController?.dispose();

    final controller = VideoPlayerController.networkUrl(Uri.parse(_videos[index]));
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      controller.addListener(_onControllerUpdated);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _videoIndex = index;
        _isInitializing = false;
      });
    } catch (_) {
      await controller.dispose();
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final ctrl = _controller;
      if (ctrl != null && ctrl.value.isInitialized && ctrl.value.isPlaying && !ctrl.value.isBuffering) {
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
    final nextIdx = (_videoIndex + 1) % _videos.length;
    await _loadVideo(nextIdx);
  }

  void _submitWithdrawal() {
    final account = _payoutController.text.trim();
    if (_coins < 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimum 50 coins required to withdraw.')),
      );
      return;
    }
    if (account.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter UPI ID or payout account details.')),
      );
      return;
    }

    setState(() {
      _coins -= 50;
      _requests.insert(
        0,
        WithdrawalRequest(
          coins: 50,
          payoutAccount: account,
          status: 'Pending Admin Approval',
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Withdrawal request submitted!')),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.removeListener(_onControllerUpdated);
    _controller?.dispose();
    _payoutController.dispose();
    super.dispose();
  }

  Widget _buildWatchTab() {
    final ctrl = _controller;
    final bool ready = !_isInitializing && ctrl != null && ctrl.value.isInitialized;
    final bool buffering = ctrl != null && ctrl.value.isBuffering;

    return Column(
      children: [
        Expanded(
          child: Container(
            color: Colors.black,
            width: double.infinity,
            child: Center(
              child: ready
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        AspectRatio(
                          aspectRatio: ctrl.value.aspectRatio,
                          child: VideoPlayer(ctrl),
                        ),
                        if (buffering) const CircularProgressIndicator(color: Colors.white),
                      ],
                    )
                  : const CircularProgressIndicator(color: Colors.white),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF18181B),
          child: Column(
            children: [
              Text(
                'Video ${_videoIndex + 1}/${_videos.length}  |  Watch: ${_watchedSeconds}s  |  Coins: $_coins',
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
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
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.account_balance_wallet, size: 48, color: Colors.deepPurple),
                const SizedBox(height: 8),
                const Text('Available Coins', style: TextStyle(fontSize: 16)),
                Text(
                  '$_coins',
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _payoutController,
          decoration: const InputDecoration(
            labelText: 'UPI ID / Payout Details',
            hintText: 'example@upi',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _submitWithdrawal,
          child: const Text('Request Withdrawal (50 Coins)'),
        ),
        const SizedBox(height: 20),
        const Text('Withdrawal Requests', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_requests.isEmpty)
          const Text('No requests yet.')
        else
          ..._requests.map(
            (r) => Card(
              child: ListTile(
                title: Text('${r.coins} Coins -> ${r.payoutAccount}'),
                subtitle: Text('Status: ${r.status}'),
              ),
            ),
          ),
      ],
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
