import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() {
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

  final List<String> _sampleVideos = [
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ];

  void _addRewardCoins(int amount) {
    setState(() {
      _coins += amount;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('+$amount Coins added! Total: $_coins')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      WatchFeedTab(
        videos: _sampleVideos,
        coins: _coins,
        onRewardEarned: () => _addRewardCoins(10),
      ),
      WalletTab(coins: _coins),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ReelsCash Pro'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '🪙 $_coins',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.play_circle_outline),
            selectedIcon: Icon(Icons.play_circle),
            label: 'Watch & Earn',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }
}

class WatchFeedTab extends StatefulWidget {
  final List<String> videos;
  final int coins;
  final VoidCallback onRewardEarned;

  const WatchFeedTab({
    super.key,
    required this.videos,
    required this.coins,
    required this.onRewardEarned,
  });

  @override
  State<WatchFeedTab> createState() => _WatchFeedTabState();
}

class _WatchFeedTabState extends State<WatchFeedTab> {
  int _currentIndex = 0;
  VideoPlayerController? _controller;
  bool _rewardClaimedForCurrent = false;

  @override
  void initState() {
    super.initState();
    _loadVideo(_currentIndex);
  }

  Future<void> _loadVideo(int index) async {
    _rewardClaimedForCurrent = false;
    await _controller?.dispose();
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.videos[index]),
    );
    _controller = controller;
    await controller.initialize();
    controller.addListener(_checkProgress);
    controller.setLooping(true);
    await controller.play();
    if (mounted) setState(() {});
  }

  void _checkProgress() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    final pos = c.value.position.inSeconds;
    final dur = c.value.duration.inSeconds;
    if (dur > 0 && pos >= dur - 1 && !_rewardClaimedForCurrent) {
      _rewardClaimedForCurrent = true;
      widget.onRewardEarned();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_checkProgress);
    _controller?.dispose();
    super.dispose();
  }

  void _nextVideo() {
    final next = (_currentIndex + 1) % widget.videos.length;
    setState(() => _currentIndex = next);
    _loadVideo(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Column(
      children: [
        Expanded(
          child: Container(
            color: Colors.black,
            child: (c != null && c.value.isInitialized)
                ? Center(
                    child: AspectRatio(
                      aspectRatio: c.value.aspectRatio,
                      child: VideoPlayer(c),
                    ),
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Video ${_currentIndex + 1}/${widget.videos.length} • Watch till end for +10 coins',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _nextVideo,
                icon: const Icon(Icons.skip_next),
                label: const Text('Next'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class WalletTab extends StatelessWidget {
  final int coins;
  const WalletTab({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    final approxRupees = (coins / 100).toStringAsFixed(2);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('Available Coins', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    '$coins',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Estimated Value: ₹$approxRupees (100 coins = ₹1)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Note: Live AdMob ads, cloud balance save, and Admin payout approval will be connected next.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
