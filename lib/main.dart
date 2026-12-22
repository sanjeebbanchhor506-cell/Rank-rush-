import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  await appStore.init();
  runApp(const RankRushApp());
}

const Color kBgColor = Color(0xFF070709);
const Color kCardColor = Color(0xFF121216);
const Color kBorderColor = Color(0xFF22222A);
const Color kPurple = Color(0xFF9333EA);
const Color kPurpleLight = Color(0xFFA855F7);
const Color kGreen = Color(0xFF10B981);
const Color kBlue = Color(0xFF3B82F6);
const Color kRed = Color(0xFFEF4444);
const Color kGold = Color(0xFFFFD700);
const Color kSilver = Color(0xFFC0C0C0);
const Color kBronze = Color(0xFFCD7F32);

// ==================== MODELS ====================
class MatchItem {
  String id;
  String title;
  String game;
  String mode;
  String time;
  double prize;
  double perKill;
  double entryFee;
  int totalSlots;
  int joinedSlots;
  String roomId;
  String roomPass;
  String status;
  String imageUrl;
  String rules;
  List<String> joinedPlayers;

  MatchItem({
    required this.id,
    required this.title,
    required this.game,
    required this.mode,
    required this.time,
    required this.prize,
    required this.perKill,
    required this.entryFee,
    this.totalSlots = 50,
    this.joinedSlots = 0,
    this.roomId = '',
    this.roomPass = '',
    this.status = 'UPCOMING',
    this.imageUrl = '',
    this.rules = '1. No hacking / cheating\n2. No teaming in Solo\n3. Emulator not allowed\n4. Room ID match se 10 min pehle milega\n5. Screen record zaroor rakhein',
    List<String>? joinedPlayers,
  }) : joinedPlayers = joinedPlayers ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'game': game,
        'mode': mode,
        'time': time,
        'prize': prize,
        'perKill': perKill,
        'entryFee': entryFee,
        'totalSlots': totalSlots,
        'joinedSlots': joinedSlots,
        'roomId': roomId,
        'roomPass': roomPass,
        'status': status,
        'imageUrl': imageUrl,
        'rules': rules,
        'joinedPlayers': joinedPlayers,
      };

  factory MatchItem.fromJson(Map<String, dynamic> j) => MatchItem(
        id: j['id'] ?? '#000',
        title: j['title'] ?? '',
        game: j['game'] ?? 'FREE FIRE',
        mode: j['mode'] ?? 'BR SOLO',
        time: j['time'] ?? '',
        prize: (j['prize'] ?? 0).toDouble(),
        perKill: (j['perKill'] ?? 0).toDouble(),
        entryFee: (j['entryFee'] ?? 0).toDouble(),
        totalSlots: j['totalSlots'] ?? 50,
        joinedSlots: j['joinedSlots'] ?? 0,
        roomId: j['roomId'] ?? '',
        roomPass: j['roomPass'] ?? '',
        status: j['status'] ?? 'UPCOMING',
        imageUrl: j['imageUrl'] ?? '',
        rules: j['rules'] ?? '',
        joinedPlayers: List<String>.from(j['joinedPlayers'] ?? []),
      );
}

class WalletTransaction {
  String id;
  String type; // DEPOSIT, WITHDRAW, MATCH_ENTRY, PRIZE, ADMIN_ADJUST
  double amount;
  String status; // PENDING, SUCCESS, REJECTED
  String date;
  String remark;

  WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.status,
    required this.date,
    required this.remark,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'status': status,
        'date': date,
        'remark': remark,
      };

  factory WalletTransaction.fromJson(Map<String, dynamic> j) => WalletTransaction(
        id: j['id'] ?? '',
        type: j['type'] ?? 'DEPOSIT',
        amount: (j['amount'] ?? 0).toDouble(),
        status: j['status'] ?? 'SUCCESS',
        date: j['date'] ?? '',
        remark: j['remark'] ?? '',
      );
}

class DepositRequest {
  String id;
  String userIgn;
  String userUid;
  double amount;
  String utr;
  String status; // PENDING, APPROVED, REJECTED
  String date;
  String txId;

  DepositRequest({
    required this.id,
    required this.userIgn,
    required this.userUid,
    required this.amount,
    required this.utr,
    required this.status,
    required this.date,
    required this.txId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userIgn': userIgn,
        'userUid': userUid,
        'amount': amount,
        'utr': utr,
        'status': status,
        'date': date,
        'txId': txId,
      };

  factory DepositRequest.fromJson(Map<String, dynamic> j) => DepositRequest(
        id: j['id'] ?? '',
        userIgn: j['userIgn'] ?? '',
        userUid: j['userUid'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        utr: j['utr'] ?? '',
        status: j['status'] ?? 'PENDING',
        date: j['date'] ?? '',
        txId: j['txId'] ?? '',
      );
}

class WithdrawRequest {
  String id;
  String userIgn;
  String userUid;
  double amount;
  String upiId;
  String status; // PENDING, PAID, REJECTED
  String date;
  String txId;

  WithdrawRequest({
    required this.id,
    required this.userIgn,
    required this.userUid,
    required this.amount,
    required this.upiId,
    required this.status,
    required this.date,
    required this.txId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userIgn': userIgn,
        'userUid': userUid,
        'amount': amount,
        'upiId': upiId,
        'status': status,
        'date': date,
        'txId': txId,
      };

  factory WithdrawRequest.fromJson(Map<String, dynamic> j) => WithdrawRequest(
        id: j['id'] ?? '',
        userIgn: j['userIgn'] ?? '',
        userUid: j['userUid'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        upiId: j['upiId'] ?? '',
        status: j['status'] ?? 'PENDING',
        date: j['date'] ?? '',
        txId: j['txId'] ?? '',
      );
}

// ==================== GLOBAL STORE ====================
class RankRushStore extends ChangeNotifier {
  double deposit = 0;
  double winnings = 0;

  String currentUid = '';
  String currentIgn = 'PLAYER';
  String noticeText = 'Notice: Room ID & Password match se 10 minute pehle milega. Support 24/7 active.';

  // Payment Settings (Admin editable)
  String adminUpiId = 'rankrush@upi';
  String adminQrUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=upi://pay?pa=rankrush@upi&pn=RankRush';
  double minDeposit = 10;
  double maxDeposit = 10000;
  double minWithdraw = 10;
  double maxWithdraw = 10000;

  List<MatchItem> matches = [];

  List<Map<String, dynamic>> weeklyLeaderboard = [];

  List<Map<String, dynamic>> monthlyLeaderboard = [];

  List<WalletTransaction> transactions = [];
  List<DepositRequest> depositRequests = [];
  List<WithdrawRequest> withdrawRequests = [];

  double get totalBalance => deposit + winnings;

  String _nowStr() {
    final n = DateTime.now();
    return '${n.day.toString().padLeft(2, '0')}/${n.month.toString().padLeft(2, '0')}/${n.year} ${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('clean_v25') != 'yes') {
      await prefs.clear();
      await prefs.setString('clean_v25', 'yes');
    }
    deposit = prefs.getDouble('deposit') ?? 0;
    winnings = prefs.getDouble('winnings') ?? 0;
    currentIgn = prefs.getString('currentIgn') ?? 'SANJEEB_BANCHHOR';
    currentUid = prefs.getString('currentUid') ?? '1234567890';
    noticeText = prefs.getString('noticeText') ?? noticeText;
    adminUpiId = prefs.getString('adminUpiId') ?? adminUpiId;
    adminQrUrl = prefs.getString('adminQrUrl') ?? adminQrUrl;
    minDeposit = prefs.getDouble('minDeposit') ?? 10;
    maxDeposit = prefs.getDouble('maxDeposit') ?? 10000;
    minWithdraw = prefs.getDouble('minWithdraw') ?? 10;
    maxWithdraw = prefs.getDouble('maxWithdraw') ?? 10000;

    final txRaw = prefs.getString('transactions');
    if (txRaw != null) {
      transactions = List<WalletTransaction>.from(
        jsonDecode(txRaw).map((e) => WalletTransaction.fromJson(e)),
      );
    }
    final depRaw = prefs.getString('depositRequests');
    if (depRaw != null) {
      depositRequests = List<DepositRequest>.from(
        jsonDecode(depRaw).map((e) => DepositRequest.fromJson(e)),
      );
    }
    final wdRaw = prefs.getString('withdrawRequests');
    if (wdRaw != null) {
      withdrawRequests = List<WithdrawRequest>.from(
        jsonDecode(wdRaw).map((e) => WithdrawRequest.fromJson(e)),
      );
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('deposit', deposit);
    await prefs.setDouble('winnings', winnings);
    await prefs.setString('currentIgn', currentIgn);
    await prefs.setString('currentUid', currentUid);
    await prefs.setString('noticeText', noticeText);
    await prefs.setString('adminUpiId', adminUpiId);
    await prefs.setString('adminQrUrl', adminQrUrl);
    await prefs.setDouble('minDeposit', minDeposit);
    await prefs.setDouble('maxDeposit', maxDeposit);
    await prefs.setDouble('minWithdraw', minWithdraw);
    await prefs.setDouble('maxWithdraw', maxWithdraw);
    await prefs.setString('transactions', jsonEncode(transactions.map((e) => e.toJson()).toList()));
    await prefs.setString('depositRequests', jsonEncode(depositRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('withdrawRequests', jsonEncode(withdrawRequests.map((e) => e.toJson()).toList()));
  }

  void updatePaymentSettings({
    required String upi,
    required String qrUrl,
    required double minDep,
    required double maxDep,
    required double minWd,
    required double maxWd,
  }) {
    adminUpiId = upi.trim();
    adminQrUrl = qrUrl.trim();
    minDeposit = minDep;
    maxDeposit = maxDep;
    minWithdraw = minWd;
    maxWithdraw = maxWd;
    _save();
    notifyListeners();
  }

  String? submitDepositRequest(double amount, String utr) {
    if (amount < minDeposit || amount > maxDeposit) {
      return 'Amount must be between ₹${minDeposit.toStringAsFixed(0)} and ₹${maxDeposit.toStringAsFixed(0)}';
    }
    if (utr.trim().length < 6) {
      return 'Enter valid UTR / Transaction ID';
    }

    final txId = 'TX${DateTime.now().millisecondsSinceEpoch}';
    final reqId = 'DEP${DateTime.now().millisecondsSinceEpoch}';
    final now = _nowStr();

    depositRequests.insert(
      0,
      DepositRequest(
        id: reqId,
        userIgn: currentIgn,
        userUid: currentUid,
        amount: amount,
        utr: utr.trim(),
        status: 'PENDING',
        date: now,
        txId: txId,
      ),
    );

    transactions.insert(
      0,
      WalletTransaction(
        id: txId,
        type: 'DEPOSIT',
        amount: amount,
        status: 'PENDING',
        date: now,
        remark: 'UTR: ${utr.trim()} (Awaiting Admin Approval)',
      ),
    );

    _save();
    notifyListeners();
    return null;
  }

  void approveDepositRequest(DepositRequest req) {
    if (req.status != 'PENDING') return;
    req.status = 'APPROVED';
    deposit += req.amount;
    for (final tx in transactions) {
      if (tx.id == req.txId) {
        tx.status = 'SUCCESS';
        tx.remark = 'Deposit Approved (UTR: ${req.utr})';
      }
    }
    _save();
    notifyListeners();
  }

  void rejectDepositRequest(DepositRequest req) {
    if (req.status != 'PENDING') return;
    req.status = 'REJECTED';
    for (final tx in transactions) {
      if (tx.id == req.txId) {
        tx.status = 'REJECTED';
        tx.remark = 'Deposit Rejected (UTR: ${req.utr})';
      }
    }
    _save();
    notifyListeners();
  }

  String? submitWithdrawRequest(double amount, String upiId) {
    if (amount < minWithdraw || amount > maxWithdraw) {
      return 'Amount must be between ₹${minWithdraw.toStringAsFixed(0)} and ₹${maxWithdraw.toStringAsFixed(0)}';
    }
    if (upiId.trim().isEmpty || !upiId.contains('@')) {
      return 'Enter valid UPI ID (e.g. name@upi)';
    }
    if (totalBalance < amount) {
      return 'Insufficient Balance! Available: ₹${totalBalance.toStringAsFixed(0)}';
    }

    // Deduct (Winnings first, then Deposit)
    if (winnings >= amount) {
      winnings -= amount;
    } else {
      double rem = amount - winnings;
      winnings = 0;
      deposit -= rem;
    }

    final txId = 'TX${DateTime.now().millisecondsSinceEpoch}';
    final reqId = 'WD${DateTime.now().millisecondsSinceEpoch}';
    final now = _nowStr();

    withdrawRequests.insert(
      0,
      WithdrawRequest(
        id: reqId,
        userIgn: currentIgn,
        userUid: currentUid,
        amount: amount,
        upiId: upiId.trim(),
        status: 'PENDING',
        date: now,
        txId: txId,
      ),
    );

    transactions.insert(
      0,
      WalletTransaction(
        id: txId,
        type: 'WITHDRAW',
        amount: amount,
        status: 'PENDING',
        date: now,
        remark: 'To UPI: ${upiId.trim()} (Processing)',
      ),
    );

    _save();
    notifyListeners();
    return null;
  }

  void markWithdrawPaid(WithdrawRequest req) {
    if (req.status != 'PENDING') return;
    req.status = 'PAID';
    for (final tx in transactions) {
      if (tx.id == req.txId) {
        tx.status = 'SUCCESS';
        tx.remark = 'Withdraw Paid to ${req.upiId}';
      }
    }
    _save();
    notifyListeners();
  }

  void rejectWithdrawRequest(WithdrawRequest req) {
    if (req.status != 'PENDING') return;
    req.status = 'REJECTED';
    // Refund back to deposit
    deposit += req.amount;
    for (final tx in transactions) {
      if (tx.id == req.txId) {
        tx.status = 'REJECTED';
        tx.remark = 'Withdraw Rejected & Refunded (${req.upiId})';
      }
    }
    _save();
    notifyListeners();
  }

  bool joinMatch(MatchItem match, String uid, String ign) {
    if (match.joinedSlots >= match.totalSlots) return false;
    if (totalBalance < match.entryFee) return false;

    if (winnings >= match.entryFee) {
      winnings -= match.entryFee;
    } else {
      double rem = match.entryFee - winnings;
      winnings = 0;
      deposit -= rem;
    }

    match.joinedPlayers.add('$ign ($uid)');
    match.joinedSlots = match.joinedPlayers.length;
    currentUid = uid;
    currentIgn = ign;

    transactions.insert(
      0,
      WalletTransaction(
        id: 'TX${DateTime.now().millisecondsSinceEpoch}',
        type: 'MATCH_ENTRY',
        amount: match.entryFee,
        status: 'SUCCESS',
        date: _nowStr(),
        remark: 'Entry Fee for Match ${match.id}',
      ),
    );

    _save();
    notifyListeners();
    return true;
  }

  void createMatch({
    required String title,
    required String game,
    required String mode,
    required String time,
    required double prize,
    required double perKill,
    required double entryFee,
    required String imageUrl,
    int totalSlots = 50,
  }) {
    int nextNum = 341;
    for (final m in matches) {
      int? n = int.tryParse(m.id.replaceAll('#', ''));
      if (n != null && n >= nextNum) nextNum = n + 1;
    }
    matches.insert(
      0,
      MatchItem(
        id: '#$nextNum',
        title: title,
        game: game,
        mode: mode,
        time: time,
        prize: prize,
        perKill: perKill,
        entryFee: entryFee,
        imageUrl: imageUrl,
        totalSlots: totalSlots,
      ),
    );
    _save();
    notifyListeners();
  }


  void updateMatch(
    MatchItem match, {
    required String title,
    required String game,
    required String mode,
    required String time,
    required double prize,
    required double perKill,
    required double entryFee,
    required String imageUrl,
    required int totalSlots,
  }) {
    match.title = title;
    match.game = game;
    match.mode = mode;
    match.time = time;
    match.prize = prize;
    match.perKill = perKill;
    match.entryFee = entryFee;
    match.imageUrl = imageUrl;
    match.totalSlots = totalSlots;
    _save();
    notifyListeners();
  }

  void updateRoomDetails(MatchItem match, String roomId, String roomPass) {
    match.roomId = roomId;
    match.roomPass = roomPass;
    _save();
    notifyListeners();
  }

  void updateMatchStatus(MatchItem match, String status) {
    match.status = status;
    _save();
    notifyListeners();
  }

  void updateNotice(String newNotice) {
    noticeText = newNotice.trim();
    _save();
    notifyListeners();
  }

  void adjustWallet({double addDeposit = 0, double addWinnings = 0, String remark = 'Admin Adjust'}) {
    if (addDeposit != 0) {
      deposit += addDeposit;
      transactions.insert(
        0,
        WalletTransaction(
          id: 'TX${DateTime.now().millisecondsSinceEpoch}',
          type: 'ADMIN_ADJUST',
          amount: addDeposit.abs(),
          status: 'SUCCESS',
          date: _nowStr(),
          remark: '${addDeposit > 0 ? '+' : '-'} ₹${addDeposit.abs().toStringAsFixed(0)} Deposit ($remark)',
        ),
      );
    }
    if (addWinnings != 0) {
      winnings += addWinnings;
      transactions.insert(
        0,
        WalletTransaction(
          id: 'TX${DateTime.now().millisecondsSinceEpoch + 1}',
          type: 'ADMIN_ADJUST',
          amount: addWinnings.abs(),
          status: 'SUCCESS',
          date: _nowStr(),
          remark: '${addWinnings > 0 ? '+' : '-'} ₹${addWinnings.abs().toStringAsFixed(0)} Winnings ($remark)',
        ),
      );
    }
    _save();
    notifyListeners();
  }

  void declareMatchResult({
    required String matchId,
    required String playerName,
    required int kills,
    required double prizeMoney,
    required bool isWeekly,
  }) {
    final list = isWeekly ? weeklyLeaderboard : monthlyLeaderboard;
    bool found = false;
    for (final p in list) {
      if (p['name'].toString().toUpperCase() == playerName.toUpperCase()) {
        p['kills'] = (p['kills'] as int) + kills;
        p['matches'] = (p['matches'] as int) + 1;
        found = true;
        break;
      }
    }
    if (!found) {
      list.add({
        'rank': list.length + 1,
        'name': playerName.toUpperCase(),
        'kills': kills,
        'matches': 1,
        'won': '₹${prizeMoney.toStringAsFixed(0)}',
      });
    }

    list.sort((a, b) => (b['kills'] as int).compareTo(a['kills'] as int));
    for (int i = 0; i < list.length; i++) {
      list[i]['rank'] = i + 1;
    }

    if (prizeMoney > 0) {
      if (playerName.toUpperCase() == currentIgn.toUpperCase() ||
          playerName.toUpperCase() == 'SANJEEB_BANCHHOR') {
        winnings += prizeMoney;
      }
      transactions.insert(
        0,
        WalletTransaction(
          id: 'TX${DateTime.now().millisecondsSinceEpoch}',
          type: 'PRIZE',
          amount: prizeMoney,
          status: 'SUCCESS',
          date: _nowStr(),
          remark: 'Match $matchId Prize ($kills Kills) - $playerName',
        ),
      );
    }
    _save();
    notifyListeners();
  }
}

final RankRushStore appStore = RankRushStore();

// ==================== APP ROOT ====================
class RankRushApp extends StatelessWidget {
  const RankRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rank Rush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBgColor,
        primaryColor: kPurple,
        fontFamily: 'sans-serif',
        colorScheme: const ColorScheme.dark(
          primary: kPurple,
          secondary: kGreen,
          surface: kCardColor,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ==================== SPLASH SCREEN ====================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => const MainShell(),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: kCardColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: kPurpleLight, width: 3),
                    boxShadow: [BoxShadow(color: kPurple.withOpacity(0.65), blurRadius: 30, spreadRadius: 6)],
                  ),
                  child: const Icon(Icons.local_fire_department, color: kPurpleLight, size: 60),
                ),
                const SizedBox(height: 24),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 2),
                    children: [
                      TextSpan(text: 'RANK ', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'RUSH', style: TextStyle(color: kPurpleLight)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('FREE FIRE TOURNAMENT ARENA', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2.0)),
                const SizedBox(height: 36),
                const SizedBox(
                  width: 140,
                  child: LinearProgressIndicator(minHeight: 3, backgroundColor: kBorderColor, valueColor: AlwaysStoppedAnimation<Color>(kPurpleLight)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== MAIN SHELL ====================
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const GameScreen(),
      const LeaderboardScreen(),
      const WalletScreen(),
      const ProfileScreen(),
    ];

    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: kBgColor,
          body: SafeArea(
            child: Column(
              children: [
                const RankRushHeader(),
                Expanded(child: IndexedStack(index: _currentIndex, children: screens)),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(color: Color(0xFF0A0A0E), border: Border(top: BorderSide(color: kBorderColor, width: 1))),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: const Color(0xFF0A0A0E),
              selectedItemColor: kPurpleLight,
              unselectedItemColor: const Color(0xFF6B7280),
              selectedFontSize: 11,
              unselectedFontSize: 11,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.8),
              items: const [
                BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.home_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.home)), label: 'HOME'),
                BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.emoji_events_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.emoji_events)), label: 'GAME'),
                BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.workspace_premium_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.workspace_premium)), label: 'LEADERBOARD'),
                BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.account_balance_wallet_outlined)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.account_balance_wallet)), label: 'WALLET'),
                BottomNavigationBarItem(icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.person_outline)), activeIcon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.person)), label: 'PROFILE'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class RankRushHeader extends StatelessWidget {
  const RankRushHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(color: kBgColor, border: Border(bottom: BorderSide(color: kBorderColor, width: 1))),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: kCardColor, shape: BoxShape.circle, border: Border.all(color: kPurple.withOpacity(0.6), width: 1.5)),
            child: const Icon(Icons.local_fire_department, color: kPurpleLight, size: 24),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('SERVER ONLINE', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                  const SizedBox(width: 5),
                  Container(width: 7, height: 7, decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle)),
                ],
              ),
              const SizedBox(height: 2),
              RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  children: [
                    TextSpan(text: 'RANK ', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'RUSH', style: TextStyle(color: kPurpleLight)),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: kBorderColor)),
            child: Row(
              children: [
                Text('₹${appStore.totalBalance.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(width: 8),
                const Icon(Icons.account_balance_wallet_outlined, color: kPurpleLight, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== HOME SCREEN ====================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final upcoming = appStore.matches.take(2).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeStrip(),
          const SizedBox(height: 16),
          _buildHeroBanner(),
          const SizedBox(height: 20),
          const Text('QUICK ACTIONS', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          _buildQuickActions(),
          const SizedBox(height: 20),
          _buildStatsStrip(),
          const SizedBox(height: 20),
          const Text('LIVE & UPCOMING MATCHES', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
          const SizedBox(height: 10),
          if (upcoming.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
              child: const Column(
                children: [
                  Icon(Icons.sports_esports_outlined, color: Colors.white24, size: 42),
                  SizedBox(height: 10),
                  Text('NO MATCHES YET', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 13)),
                  SizedBox(height: 4),
                  Text('Admin Panel se naya match create hone par yahan dikhega.', style: TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            )
          else
            ...upcoming.map((m) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _buildMiniMatchCard(context, m))),
          const SizedBox(height: 8),
          _buildHowItWorks(),
          const SizedBox(height: 20),
          _buildNoticeCard(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildWelcomeStrip() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: kPurple.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: kPurpleLight, width: 1.5)),
            child: const Icon(Icons.person, color: kPurpleLight),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('WELCOME, ${appStore.currentIgn}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 3),
                Text('UID: ${appStore.currentUid} ✓', style: const TextStyle(color: kGreen, fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: kPurple.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: Text('₹${appStore.totalBalance.toStringAsFixed(0)}', style: const TextStyle(color: kPurpleLight, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(colors: [Color(0xFF3B0764), Color(0xFF121216)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: kPurple.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(6)),
            child: const Text('FEATURED TOURNAMENT', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 12),
          const Text('WIN BIG PRIZES\nEVERY DAY!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.1)),
          const SizedBox(height: 8),
          const Text('50 Players • Per Kill ₹15 • Instant Withdraw', style: TextStyle(color: Color(0xFFD1D5DB), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.sports_esports, 'label': 'Play', 'color': kPurpleLight},
      {'icon': Icons.add_card, 'label': 'Add Cash', 'color': kGreen},
      {'icon': Icons.emoji_events, 'label': 'Ranking', 'color': Colors.amber},
      {'icon': Icons.card_giftcard, 'label': 'Refer', 'color': kBlue},
    ];
    return Row(
      children: actions.map((a) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
            child: Column(
              children: [
                Icon(a['icon'] as IconData, color: a['color'] as Color, size: 24),
                const SizedBox(height: 6),
                Text(a['label'] as String, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatsStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('${appStore.matches.length}', 'TOTAL MATCHES', kPurpleLight),
          Container(width: 1, height: 30, color: kBorderColor),
          _statItem('50', 'MAX SLOTS', kGreen),
          Container(width: 1, height: 30, color: kBorderColor),
          _statItem('₹0', 'PRIZE POOL', Colors.amber),
        ],
      ),
    );
  }

  Widget _statItem(String val, String label, Color color) {
    return Column(
      children: [
        Text(val, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 15)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 9)),
      ],
    );
  }

  Widget _buildMiniMatchCard(BuildContext context, MatchItem m) {
    return Container(
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMatchBanner(m, height: 90),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${m.id} • ${m.title.replaceAll('\n', ' ')}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                    Text(m.time, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _miniDetail('PRIZE', '₹${m.prize.toStringAsFixed(0)}', kGreen),
                    _miniDetail('PER KILL', '₹${m.perKill.toStringAsFixed(0)}', Colors.amber),
                    _miniDetail('ENTRY', '₹${m.entryFee.toStringAsFixed(0)}', kPurpleLight),
                    _miniDetail('SLOTS', '${m.joinedSlots}/${m.totalSlots}', Colors.white),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => showJoinMatchDialog(context, m),
                    style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: const Text('JOIN MATCH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniDetail(String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 9)),
        const SizedBox(height: 2),
        Text(val, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _buildHowItWorks() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HOW IT WORKS', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          SizedBox(height: 10),
          Text('1. Wallet me Add Cash karein (UTR submit karein)', style: TextStyle(color: Colors.white70, fontSize: 12)),
          SizedBox(height: 4),
          Text('2. Match join karein (Max 50 Slots)', style: TextStyle(color: Colors.white70, fontSize: 12)),
          SizedBox(height: 4),
          Text('3. Room ID/Pass milega, khelo aur Jeeto!', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildNoticeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF0F1714), borderRadius: BorderRadius.circular(14), border: Border.all(color: kGreen.withOpacity(0.4))),
      child: Row(
        children: [
          const Icon(Icons.notifications_active, color: kGreen, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(appStore.noticeText, style: const TextStyle(color: Colors.white70, fontSize: 11))),
        ],
      ),
    );
  }
}

Widget _buildMatchBanner(MatchItem m, {double height = 150}) {
  return Container(
    height: height,
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF2E1065), Color(0xFF7E22CE), Color(0xFF1E1B4B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (m.imageUrl.trim().isNotEmpty)
          Image.network(m.imageUrl.trim(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black.withOpacity(0.65), Colors.black.withOpacity(0.15), Colors.black.withOpacity(0.65)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          top: 10,
          left: 14,
          child: Text(
            m.game,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: 1, shadows: [Shadow(color: Colors.black, blurRadius: 6)]),
          ),
        ),
        Positioned(
          top: 10,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(6)),
            child: Text(m.status, style: const TextStyle(color: kGreen, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    ),
  );
}

// ==================== JOIN & RULES DIALOGS ====================
void showJoinMatchDialog(BuildContext context, MatchItem m) {
  final uidCtrl = TextEditingController(text: appStore.currentUid);
  final ignCtrl = TextEditingController(text: appStore.currentIgn);

  showDialog(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: kCardColor,
        title: Text('Join ${m.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Entry Fee: ₹${m.entryFee.toStringAsFixed(0)} | Slots: ${m.joinedSlots}/${m.totalSlots}', style: const TextStyle(color: kPurpleLight, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: uidCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Free Fire UID', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: ignCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'In-Game Name', labelStyle: TextStyle(color: Colors.white70)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () {
              bool ok = appStore.joinMatch(m, uidCtrl.text.trim(), ignCtrl.text.trim());
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok ? 'Match Joined! Slots: ${m.joinedSlots}/${m.totalSlots}' : 'Failed: Slots Full or Low Balance!'),
                  backgroundColor: ok ? kGreen : kRed,
                ),
              );
            },
            child: const Text('CONFIRM JOIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      );
    },
  );
}

void showRulesDialog(BuildContext context, MatchItem m) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCardColor,
      title: Text('Rules - ${m.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      content: Text(m.rules, style: const TextStyle(color: Colors.white70, height: 1.5)),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kPurple),
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

// ==================== GAME SCREEN ====================
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String selectedGame = 'ALL GAMES';
  String selectedStatus = 'UPCOMING';
  final List<String> games = ['ALL GAMES'];

  @override
  Widget build(BuildContext context) {
    final filtered = appStore.matches.where((m) {
      final gameOk = selectedGame == 'ALL GAMES' || m.game == selectedGame;
      final statusOk = m.status == selectedStatus;
      return gameOk && statusOk;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MATCH ARENA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                  SizedBox(height: 4),
                  Text('COMPETE WITH THE BEST', style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w600, letterSpacing: 1.2)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: kBorderColor)),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: kPurpleLight, size: 16),
                    const SizedBox(width: 6),
                    Text('${appStore.matches.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: games.map((game) {
                final isSelected = selectedGame == game;
                return GestureDetector(
                  onTap: () => setState(() => selectedGame = game),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected ? kPurple : kCardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? kPurpleLight : kBorderColor),
                    ),
                    child: Text(game, style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF9CA3AF), fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
            child: Row(
              children: [
                _statusTab('UPCOMING', '${appStore.matches.where((e) => e.status == 'UPCOMING').length}', kPurple),
                _statusTab('ONGOING', '${appStore.matches.where((e) => e.status == 'ONGOING').length}', Colors.orange),
                _statusTab('COMPLETED', '${appStore.matches.where((e) => e.status == 'COMPLETED').length}', kGreen),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('NO MATCHES IN THIS CATEGORY', style: TextStyle(color: Colors.white54))),
            )
          else
            ...filtered.map((m) => Padding(padding: const EdgeInsets.only(bottom: 16), child: _buildMatchCard(context, m))),
        ],
      ),
    );
  }

  Widget _statusTab(String label, String count, Color dotColor) {
    final isSelected = selectedStatus == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedStatus = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: isSelected ? kPurple : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 6, height: 6, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
                  const SizedBox(width: 4),
                  Text(label, style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.35), borderRadius: BorderRadius.circular(8)),
                child: Text(count, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchCard(BuildContext context, MatchItem m) {
    final progress = m.totalSlots == 0 ? 0.0 : (m.joinedSlots / m.totalSlots).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: kBorderColor)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMatchBanner(m, height: 160),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: kPurple.withOpacity(0.2), borderRadius: BorderRadius.circular(6), border: Border.all(color: kPurpleLight.withOpacity(0.5))),
                      child: Text(m.id, style: const TextStyle(color: kPurpleLight, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(m.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, height: 1.2))),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorderColor)),
                      child: Text(m.time, style: const TextStyle(color: Colors.white70, fontSize: 9)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(m.mode, style: const TextStyle(color: kPurpleLight, fontSize: 10, fontWeight: FontWeight.w700)),
                if (m.roomId.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8), border: Border.all(color: kGreen.withOpacity(0.5))),
                    child: Text('Room ID: ${m.roomId}  |  Pass: ${m.roomPass}', style: const TextStyle(color: kGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(color: kBorderColor, height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statCol('PRIZE', '₹${m.prize.toStringAsFixed(0)}', kGreen),
                    _statCol('PER KILL', '₹${m.perKill.toStringAsFixed(0)}', Colors.amber),
                    _statCol('ENTRY', '₹${m.entryFee.toStringAsFixed(0)}', kPurpleLight),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: kBorderColor, height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${m.joinedSlots}/${m.totalSlots}', style: const TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 13)),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 70,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                              backgroundColor: kBorderColor,
                              valueColor: const AlwaysStoppedAnimation<Color>(kPurpleLight),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () => showRulesDialog(context, m),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: kBorderColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      child: const Text('VIEW RULES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: m.joinedSlots >= m.totalSlots ? null : () => showJoinMatchDialog(context, m),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                      ),
                      child: Text(m.joinedSlots >= m.totalSlots ? 'FULL' : 'JOIN', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

// ==================== LEADERBOARD SCREEN ====================
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool isWeekly = true;

  @override
  Widget build(BuildContext context) {
    final players = List<Map<String, dynamic>>.from(isWeekly ? appStore.weeklyLeaderboard : appStore.monthlyLeaderboard);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: kPurple.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: kPurple.withOpacity(0.5))),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: kPurpleLight, size: 8),
                SizedBox(width: 6),
                Text('ELITE RANKINGS', style: TextStyle(color: kPurpleLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic),
              children: [
                TextSpan(text: 'THE ', style: TextStyle(color: Colors.white)),
                TextSpan(text: 'ARENA ', style: TextStyle(color: kPurpleLight)),
                TextSpan(text: 'KINGS', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text('REAL-TIME GLOBAL STANDINGS (BY KILLS)', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isWeekly = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: isWeekly ? kPurple : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isWeekly ? Icons.star : Icons.star_border, color: isWeekly ? Colors.white : Colors.white54, size: 16),
                          const SizedBox(width: 6),
                          Text('WEEKLY', style: TextStyle(color: isWeekly ? Colors.white : Colors.white54, fontWeight: FontWeight.w800, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isWeekly = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: !isWeekly ? kPurple : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(!isWeekly ? Icons.star : Icons.star_border, color: !isWeekly ? Colors.white : Colors.white54, size: 16),
                          const SizedBox(width: 6),
                          Text('MONTHLY', style: TextStyle(color: !isWeekly ? Colors.white : Colors.white54, fontWeight: FontWeight.w800, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (players.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Column(
                children: [
                  Icon(Icons.emoji_events_outlined, size: 72, color: Colors.white12),
                  SizedBox(height: 16),
                  Text('NO RANKINGS YET', style: TextStyle(color: Color(0xFF6B7280), fontSize: 16, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: 1)),
                  SizedBox(height: 6),
                  Text('BE THE FIRST TO DOMINATE THE ARENA', style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1)),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: players.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _buildPlayerRow(players[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow(Map<String, dynamic> player) {
    final int rank = player['rank'] as int;
    final Color rankColor = rank == 1 ? kGold : rank == 2 ? kSilver : rank == 3 ? kBronze : kPurpleLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: rank <= 3 ? rankColor.withOpacity(0.5) : kBorderColor, width: rank <= 3 ? 1.5 : 1),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: rankColor.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: rankColor, width: 1.5)),
            alignment: Alignment.center,
            child: rank <= 3
                ? Icon(Icons.workspace_premium, color: rankColor, size: 20)
                : Text('#$rank', style: TextStyle(color: rankColor, fontWeight: FontWeight.w900, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 3),
                Text('${player['matches']} Matches • Won ${player['won']}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${player['kills']}', style: const TextStyle(color: kGreen, fontWeight: FontWeight.w900, fontSize: 18)),
              const Text('KILLS', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 9, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== WALLET & PAYMENT SCREENS ====================
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  void _showAddCashDialog(BuildContext context) {
    final amountCtrl = TextEditingController();
    final utrCtrl = TextEditingController();
    double selectedAmount = 50;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final qrUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${Uri.encodeComponent("upi://pay?pa=${appStore.adminUpiId}&pn=RankRush&am=${selectedAmount.toStringAsFixed(0)}")}';
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 16, right: 16, top: 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ADD CASH (UPI / QR)', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text('Min ₹${appStore.minDeposit.toStringAsFixed(0)} • Max ₹${appStore.maxDeposit.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Admin UPI ID:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            Row(
                              children: [
                                Text(appStore.adminUpiId, style: const TextStyle(color: kPurpleLight, fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: appStore.adminUpiId));
                                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('UPI ID Copied!')));
                                  },
                                  child: const Icon(Icons.copy, color: kPurpleLight, size: 16),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            qrUrl,
                            height: 170,
                            width: 170,
                            errorBuilder: (_, __, ___) => Container(
                              height: 170,
                              width: 170,
                              alignment: Alignment.center,
                              color: kCardColor,
                              child: const Text('QR Unavailable\nUse UPI ID', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 11)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('Scan to pay ₹${selectedAmount.toStringAsFixed(0)}', style: const TextStyle(color: kGreen, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Select / Enter Amount (₹)', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [10, 20, 50, 100, 500].map((v) {
                      return ChoiceChip(
                        label: Text('₹$v', style: TextStyle(color: selectedAmount == v.toDouble() ? Colors.white : Colors.white70)),
                        selected: selectedAmount == v.toDouble(),
                        selectedColor: kPurple,
                        backgroundColor: kBgColor,
                        onSelected: (_) {
                          setS(() {
                            selectedAmount = v.toDouble();
                            amountCtrl.text = v.toString();
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    onChanged: (v) {
                      final d = double.tryParse(v);
                      if (d != null) setS(() => selectedAmount = d);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Custom Amount ₹',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: utrCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: '12-Digit UTR / Transaction Ref No.',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        final amt = double.tryParse(amountCtrl.text) ?? selectedAmount;
                        final err = appStore.submitDepositRequest(amt, utrCtrl.text);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? 'Deposit Request Submitted! Admin approval ke baad coins add honge.'),
                            backgroundColor: err != null ? kRed : kGreen,
                          ),
                        );
                      },
                      child: const Text('SUBMIT DEPOSIT REQUEST', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context) {
    final amountCtrl = TextEditingController();
    final upiCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('WITHDRAW MONEY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Available: ₹${appStore.totalBalance.toStringAsFixed(0)}\nMin ₹${appStore.minWithdraw.toStringAsFixed(0)} • Max ₹${appStore.maxWithdraw.toStringAsFixed(0)}',
              style: const TextStyle(color: kPurpleLight, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Amount (₹)', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: upiCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Your UPI ID (name@upi)', labelStyle: TextStyle(color: Colors.white70)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text) ?? 0;
              final err = appStore.submitWithdrawRequest(amt, upiCtrl.text);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err ?? 'Withdraw Request Submitted! Admin payment ke baad Paid mark hoga.'),
                  backgroundColor: err != null ? kRed : kGreen,
                ),
              );
            },
            child: const Text('REQUEST WITHDRAW', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('WALLET MANAGEMENT', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(24), border: Border.all(color: kBorderColor)),
            child: Column(
              children: [
                const Text('TOTAL USABLE BALANCE', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.3)),
                const SizedBox(height: 10),
                Text('₹${appStore.totalBalance.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(color: const Color(0xFF18181F), borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
                        child: Column(
                          children: [
                            const Text('DEPOSIT', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text('₹${appStore.deposit.toStringAsFixed(0)}', style: const TextStyle(color: kBlue, fontSize: 18, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(color: const Color(0xFF18181F), borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
                        child: Column(
                          children: [
                            const Text('WINNINGS', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text('₹${appStore.winnings.toStringAsFixed(0)}', style: const TextStyle(color: kGreen, fontSize: 18, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCashScreen())),
              icon: const Icon(Icons.add, color: Colors.black, size: 20),
              label: const Text('ADD CASH (UPI / QR)', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () => _showWithdrawDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16161C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: kBorderColor)),
              ),
              child: const Text('WITHDRAW MONEY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 1)),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('RECENT HISTORY', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic)),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatementScreen())),
                child: const Text('STATEMENT', style: TextStyle(color: kPurpleLight, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (appStore.transactions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('NO TRANSACTIONS FOUND', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic)),
              ),
            )
          else
            ...appStore.transactions.take(5).map((tx) => _buildTxTile(tx)),
        ],
      ),
    );
  }
}

Widget _buildTxTile(WalletTransaction tx) {
  Color c = kGreen;
  IconData icon = Icons.arrow_downward;
  if (tx.type == 'WITHDRAW' || tx.type == 'MATCH_ENTRY') {
    c = kRed;
    icon = Icons.arrow_upward;
  } else if (tx.type == 'DEPOSIT') {
    c = kBlue;
    icon = Icons.add;
  } else if (tx.type == 'PRIZE') {
    c = Colors.amber;
    icon = Icons.emoji_events;
  }
  final isPending = tx.status == 'PENDING';
  final isRejected = tx.status == 'REJECTED';
  final statusColor = isRejected ? kRed : isPending ? Colors.orange : kGreen;

  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorderColor)),
    child: Row(
      children: [
        CircleAvatar(backgroundColor: c.withOpacity(0.2), radius: 18, child: Icon(icon, color: c, size: 18)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.remark, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${tx.type} • ${tx.date}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('₹${tx.amount.toStringAsFixed(0)}', style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 14)),
            Text(tx.status, style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    ),
  );
}

class StatementScreen extends StatefulWidget {
  const StatementScreen({super.key});

  @override
  State<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends State<StatementScreen> {
  String filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final list = appStore.transactions.where((tx) {
      if (filter == 'ALL') return true;
      if (filter == 'MATCH') return tx.type == 'MATCH_ENTRY';
      if (filter == 'PRIZE') return tx.type == 'PRIZE';
      return tx.type == filter;
    }).toList();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        title: const Text('STATEMENT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        iconTheme: const IconThemeData(color: kPurpleLight),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: ['ALL', 'DEPOSIT', 'WITHDRAW', 'MATCH', 'PRIZE'].map((f) {
                final sel = filter == f;
                return GestureDetector(
                  onTap: () => setState(() => filter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: sel ? kPurple : kCardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? kPurpleLight : kBorderColor)),
                    child: Text(f, style: TextStyle(color: sel ? Colors.white : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('NO TRANSACTIONS FOUND', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _buildTxTile(list[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

// ==================== PROFILE SCREEN (SECRET ADMIN) ====================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _secretTapCount = 0;

  void _onSecretFooterTap() {
    _secretTapCount++;
    if (_secretTapCount >= 5) {
      _secretTapCount = 0;
      _askAdminPin();
    } else if (_secretTapCount >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: const Duration(milliseconds: 600), content: Text('Tap ${5 - _secretTapCount} more time(s)...')),
      );
    }
  }

  void _askAdminPin() {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('ADMIN VERIFICATION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Enter Secret Admin PIN', labelStyle: TextStyle(color: Colors.white70)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () {
              if (pinCtrl.text.trim() == '1234') {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()));
              } else {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wrong Admin PIN!'), backgroundColor: kRed));
              }
            },
            child: const Text('UNLOCK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('SECURITY & ACCOUNT', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              Text('LOGOUT', style: TextStyle(color: kRed, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: const Color(0xFF14141A),
                  shape: BoxShape.circle,
                  border: Border.all(color: kPurpleLight, width: 2.5),
                  boxShadow: [BoxShadow(color: kPurple.withOpacity(0.45), blurRadius: 18, spreadRadius: 2)],
                ),
                child: const Icon(Icons.person_outline, color: kPurpleLight, size: 44),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: kGreen, shape: BoxShape.circle, border: Border.all(color: kBgColor, width: 2)),
                  child: const Icon(Icons.verified, color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(appStore.currentIgn, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
          const SizedBox(height: 4),
          Text(appStore.currentUid.isEmpty ? 'UID NOT LINKED' : 'UID: ${appStore.currentUid}', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.w600)),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _statCard('${appStore.matches.length}', 'PLAYED', Colors.white)),
              const SizedBox(width: 10),
              Expanded(child: _statCard('₹${appStore.winnings.toStringAsFixed(0)}', 'WON', kGreen)),
              const SizedBox(width: 10),
              Expanded(child: _statCard('${(appStore.weeklyLeaderboard.isNotEmpty ? appStore.weeklyLeaderboard[0]['kills'] : 0)}', 'TOP KILLS', kPurpleLight)),
            ],
          ),
          const SizedBox(height: 20),
          _menuCard(icon: Icons.person_outline, title: 'PERSONAL INFO', subtitle: 'EDIT PROFILE'),
          const SizedBox(height: 10),
          _menuCard(icon: Icons.bar_chart, title: 'GAME STATISTICS', subtitle: 'LIFETIME DATA'),
          const SizedBox(height: 10),
          _menuCard(icon: Icons.share_outlined, title: 'REFER & EARN', subtitle: 'REDEEM BONUS'),
          const SizedBox(height: 10),
          _menuCard(icon: Icons.help_outline, title: 'SUPPORT', subtitle: '24/7 LIVE HELP'),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: _onSecretFooterTap,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Text('PRODUCTION ENVIRONMENT • V2.4.0', style: TextStyle(color: Color(0xFF4B5563), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.4)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: valueColor, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _menuCard({required IconData icon, required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: const Color(0xFF18181F), borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorderColor)),
            child: Icon(icon, color: Colors.white70, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.6)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF6B7280), size: 20),
        ],
      ),
    );
  }
}

// ==================== ADMIN PANEL ====================
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final titleCtrl = TextEditingController();
  final timeCtrl = TextEditingController(text: '08:00 PM | 05 SEP');
  final prizeCtrl = TextEditingController(text: '700');
  final killCtrl = TextEditingController(text: '15');
  final entryCtrl = TextEditingController(text: '20');
  final slotsCtrl = TextEditingController(text: '50');
  final imageCtrl = TextEditingController();

  final noticeCtrl = TextEditingController(text: appStore.noticeText);
  final upiCtrl = TextEditingController(text: appStore.adminUpiId);
  final qrCtrl = TextEditingController(text: appStore.adminQrUrl);
  final minDepCtrl = TextEditingController(text: appStore.minDeposit.toStringAsFixed(0));
  final maxDepCtrl = TextEditingController(text: appStore.maxDeposit.toStringAsFixed(0));
  final minWdCtrl = TextEditingController(text: appStore.minWithdraw.toStringAsFixed(0));
  final maxWdCtrl = TextEditingController(text: appStore.maxWithdraw.toStringAsFixed(0));

  final depositAdjCtrl = TextEditingController(text: '0');
  final winningsAdjCtrl = TextEditingController(text: '0');

  String selectedGame = 'FREE FIRE';
  String selectedMode = 'BR SOLO';

  void _savePaymentSettings() {
    appStore.updatePaymentSettings(
      upi: upiCtrl.text,
      qrUrl: qrCtrl.text,
      minDep: double.tryParse(minDepCtrl.text) ?? 10,
      maxDep: double.tryParse(maxDepCtrl.text) ?? 10000,
      minWd: double.tryParse(minWdCtrl.text) ?? 10,
      maxWd: double.tryParse(maxWdCtrl.text) ?? 10000,
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Settings Saved!'), backgroundColor: kGreen));
  }

  void _createMatch() {
    if (titleCtrl.text.trim().isEmpty) return;
    appStore.createMatch(
      title: titleCtrl.text.trim(),
      game: selectedGame,
      mode: '$selectedMode • $selectedGame BATTLE ROYALE TOURNAMENT',
      time: timeCtrl.text.trim(),
      prize: double.tryParse(prizeCtrl.text) ?? 700,
      perKill: double.tryParse(killCtrl.text) ?? 15,
      entryFee: double.tryParse(entryCtrl.text) ?? 20,
      imageUrl: imageCtrl.text.trim(),
      totalSlots: int.tryParse(slotsCtrl.text) ?? 50,
    );
    titleCtrl.clear();
    imageCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New Match Created!'), backgroundColor: kGreen));
  }

  void _applyWalletAdjust() {
    double d = double.tryParse(depositAdjCtrl.text) ?? 0;
    double w = double.tryParse(winningsAdjCtrl.text) ?? 0;
    appStore.adjustWallet(addDeposit: d, addWinnings: w);
    depositAdjCtrl.text = '0';
    winningsAdjCtrl.text = '0';
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wallet Adjusted!'), backgroundColor: kGreen));
  }

  void _showPlayersListDialog(MatchItem m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: Text('Joined Players (${m.joinedSlots}/${m.totalSlots})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        content: SizedBox(
          width: double.maxFinite,
          child: m.joinedPlayers.isEmpty
              ? const Padding(padding: EdgeInsets.all(16), child: Text('No players joined yet.', style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: m.joinedPlayers.length,
                  itemBuilder: (_, i) => ListTile(
                    dense: true,
                    leading: CircleAvatar(backgroundColor: kPurple.withOpacity(0.25), child: Text('${i + 1}', style: const TextStyle(color: kPurpleLight, fontSize: 12, fontWeight: FontWeight.bold))),
                    title: Text(m.joinedPlayers[i], style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                ),
        ),
        actions: [
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kPurple), onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }


  void _showEditMatchDialog(MatchItem m) {
    final eTitle = TextEditingController(text: m.title);
    final eImage = TextEditingController(text: m.imageUrl);
    final eTime = TextEditingController(text: m.time);
    final ePrize = TextEditingController(text: m.prize.toStringAsFixed(0));
    final eKill = TextEditingController(text: m.perKill.toStringAsFixed(0));
    final eEntry = TextEditingController(text: m.entryFee.toStringAsFixed(0));
    final eSlots = TextEditingController(text: m.totalSlots.toString());
    String eGame = ['FREE FIRE', 'BGMI', 'COD MOBILE'].contains(m.game) ? m.game : 'FREE FIRE';
    String eMode = m.mode.split(' • ').first;
    if (!['BR SOLO', 'BR DUO', 'BR SQUAD'].contains(eMode)) eMode = 'BR SOLO';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: kCardColor,
          title: Text('Edit Match ${m.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: eTitle, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Match Title', labelStyle: TextStyle(color: Colors.white70))),
                const SizedBox(height: 8),
                TextField(controller: eImage, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Photo / Banner URL', labelStyle: TextStyle(color: Colors.white70))),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: eGame,
                  dropdownColor: kCardColor,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Game', labelStyle: TextStyle(color: Colors.white70)),
                  items: ['FREE FIRE', 'BGMI', 'COD MOBILE'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (v) => setS(() => eGame = v!),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: eMode,
                  dropdownColor: kCardColor,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Mode', labelStyle: TextStyle(color: Colors.white70)),
                  items: ['BR SOLO', 'BR DUO', 'BR SQUAD'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (v) => setS(() => eMode = v!),
                ),
                const SizedBox(height: 8),
                TextField(controller: eTime, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Date & Time', labelStyle: TextStyle(color: Colors.white70))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: TextField(controller: ePrize, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Prize ₹', labelStyle: TextStyle(color: Colors.white70)))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: eKill, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Per Kill ₹', labelStyle: TextStyle(color: Colors.white70)))),
                    const SizedBox(width: 6),
                    Expanded(child: TextField(controller: eEntry, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Entry ₹', labelStyle: TextStyle(color: Colors.white70)))),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(controller: eSlots, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Max Slots (50)', labelStyle: TextStyle(color: Colors.white70))),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kPurple),
              onPressed: () {
                if (eTitle.text.trim().isEmpty) return;
                appStore.updateMatch(
                  m,
                  title: eTitle.text.trim(),
                  game: eGame,
                  mode: '$eMode • $eGame BATTLE ROYALE TOURNAMENT',
                  time: eTime.text.trim(),
                  prize: double.tryParse(ePrize.text) ?? m.prize,
                  perKill: double.tryParse(eKill.text) ?? m.perKill,
                  entryFee: double.tryParse(eEntry.text) ?? m.entryFee,
                  imageUrl: eImage.text.trim(),
                  totalSlots: int.tryParse(eSlots.text) ?? m.totalSlots,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Match Updated Successfully!'), backgroundColor: kGreen));
              },
              child: const Text('SAVE CHANGES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showRoomDialog(MatchItem m) {
    final rId = TextEditingController(text: m.roomId);
    final rPass = TextEditingController(text: m.roomPass);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: Text('Room Details ${m.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: rId, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Room ID', labelStyle: TextStyle(color: Colors.white70))),
            const SizedBox(height: 8),
            TextField(controller: rPass, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Room Password', labelStyle: TextStyle(color: Colors.white70))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () {
              appStore.updateRoomDetails(m, rId.text.trim(), rPass.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showResultDialog(MatchItem m) {
    final nameCtrl = TextEditingController();
    final killsCtrl = TextEditingController();
    final prizeCtrl = TextEditingController(text: m.prize.toStringAsFixed(0));
    bool weekly = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: kCardColor,
          title: Text('Declare Winner / Kills (${m.id})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Player Name', labelStyle: TextStyle(color: Colors.white70))),
                const SizedBox(height: 8),
                TextField(controller: killsCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Kills', labelStyle: TextStyle(color: Colors.white70))),
                const SizedBox(height: 8),
                TextField(controller: prizeCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Manual Prize Amount ₹', labelStyle: TextStyle(color: Colors.white70))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('Weekly? ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Switch(value: weekly, activeColor: kPurpleLight, onChanged: (v) => setS(() => weekly = v)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kGreen),
              onPressed: () {
                int k = int.tryParse(killsCtrl.text) ?? 0;
                double p = double.tryParse(prizeCtrl.text) ?? 0;
                if (nameCtrl.text.trim().isNotEmpty) {
                  appStore.declareMatchResult(matchId: m.id, playerName: nameCtrl.text.trim(), kills: k, prizeMoney: p, isWeekly: weekly);
                }
                Navigator.pop(ctx);
              },
              child: const Text('UPDATE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingDeposits = appStore.depositRequests.where((e) => e.status == 'PENDING').toList();
    final pendingWithdraws = appStore.withdrawRequests.where((e) => e.status == 'PENDING').toList();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        title: const Text('ADMIN CONTROL PANEL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        iconTheme: const IconThemeData(color: kPurpleLight),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. PAYMENT SETTINGS (UPI + QR)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kGreen.withOpacity(0.6))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PAYMENT SETTINGS (UPI / QR / LIMITS)', style: TextStyle(color: kGreen, fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 10),
                  _adminField(upiCtrl, 'Admin UPI ID'),
                  const SizedBox(height: 8),
                  _adminField(qrCtrl, 'QR Image URL (optional)'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _adminField(minDepCtrl, 'Min Dep ₹')),
                      const SizedBox(width: 8),
                      Expanded(child: _adminField(maxDepCtrl, 'Max Dep ₹')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _adminField(minWdCtrl, 'Min Wd ₹')),
                      const SizedBox(width: 8),
                      Expanded(child: _adminField(maxWdCtrl, 'Max Wd ₹')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _savePaymentSettings,
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      child: const Text('SAVE PAYMENT SETTINGS', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. PENDING DEPOSITS (APPROVE / REJECT)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBlue.withOpacity(0.7))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PENDING DEPOSIT REQUESTS (${pendingDeposits.length})', style: const TextStyle(color: kBlue, fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 6),
                  const Text('UPI me payment verify karke UTR match karein, phir Approve dabayein.', style: TextStyle(color: Colors.white60, fontSize: 11)),
                  const SizedBox(height: 10),
                  if (pendingDeposits.isEmpty)
                    const Text('No pending deposit requests.', style: TextStyle(color: Colors.white54, fontSize: 12))
                  else
                    ...pendingDeposits.map((req) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorderColor)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${req.userIgn} (${req.userUid})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text('₹${req.amount.toStringAsFixed(0)}', style: const TextStyle(color: kGreen, fontWeight: FontWeight.w900, fontSize: 15)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('UTR: ${req.utr} • ${req.date}', style: const TextStyle(color: Colors.amber, fontSize: 11)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => appStore.approveDepositRequest(req),
                                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 8)),
                                      child: const Text('APPROVE (+COINS)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => appStore.rejectDepositRequest(req),
                                      style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed), padding: const EdgeInsets.symmetric(vertical: 8)),
                                      child: const Text('REJECT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. PENDING WITHDRAW REQUESTS (PAID / REJECT)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.orange.withOpacity(0.7))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PENDING WITHDRAW REQUESTS (${pendingWithdraws.length})', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 6),
                  const Text('User ke UPI ID par paisa bhej kar Mark Paid karein.', style: TextStyle(color: Colors.white60, fontSize: 11)),
                  const SizedBox(height: 10),
                  if (pendingWithdraws.isEmpty)
                    const Text('No pending withdraw requests.', style: TextStyle(color: Colors.white54, fontSize: 12))
                  else
                    ...pendingWithdraws.map((req) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorderColor)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${req.userIgn} (${req.userUid})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text('₹${req.amount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 15)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('UPI: ${req.upiId}', style: const TextStyle(color: kPurpleLight, fontSize: 12, fontWeight: FontWeight.bold)),
                                  GestureDetector(
                                    onTap: () {
                                      Clipboard.setData(ClipboardData(text: req.upiId));
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI ID Copied!')));
                                    },
                                    child: const Icon(Icons.copy, color: kPurpleLight, size: 16),
                                  ),
                                ],
                              ),
                              Text(req.date, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => appStore.markWithdrawPaid(req),
                                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 8)),
                                      child: const Text('MARK PAID', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => appStore.rejectWithdrawRequest(req),
                                      style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed), padding: const EdgeInsets.symmetric(vertical: 8)),
                                      child: const Text('REJECT + REFUND', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. NOTICE BOARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kPurpleLight.withOpacity(0.5))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NOTICE BOARD UPDATE', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 10),
                  _adminField(noticeCtrl, 'Home Screen Notice Text'),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () {
                        appStore.updateNotice(noticeCtrl.text);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notice Updated!'), backgroundColor: kGreen));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white),
                      child: const Text('UPDATE NOTICE', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. MANUAL WALLET ADJUST
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBlue.withOpacity(0.5))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('MANUAL WALLET ADJUST (+ / -)', style: TextStyle(color: kBlue, fontWeight: FontWeight.w900, fontSize: 13)),
                  Text('Current: Deposit ₹${appStore.deposit.toStringAsFixed(0)} | Winnings ₹${appStore.winnings.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _adminField(depositAdjCtrl, 'Deposit +/-')),
                      const SizedBox(width: 8),
                      Expanded(child: _adminField(winningsAdjCtrl, 'Win +/-')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(onPressed: _applyWalletAdjust, style: ElevatedButton.styleFrom(backgroundColor: kBlue, foregroundColor: Colors.white), child: const Text('APPLY ADJUST', style: TextStyle(fontWeight: FontWeight.w900))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 6. CREATE NEW MATCH
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kPurpleLight)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CREATE NEW MATCH (WITH PHOTO)', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 12),
                  _adminField(titleCtrl, 'Match Title'),
                  const SizedBox(height: 10),
                  _adminField(imageCtrl, 'Photo / Banner Image URL'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedGame,
                          dropdownColor: kCardColor,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(labelText: 'Game', labelStyle: TextStyle(color: Colors.white70)),
                          items: ['FREE FIRE', 'BGMI', 'COD MOBILE'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                          onChanged: (v) => setState(() => selectedGame = v!),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedMode,
                          dropdownColor: kCardColor,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(labelText: 'Mode', labelStyle: TextStyle(color: Colors.white70)),
                          items: ['BR SOLO', 'BR DUO', 'BR SQUAD'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                          onChanged: (v) => setState(() => selectedMode = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _adminField(timeCtrl, 'Date & Time (e.g. 08:00 PM | 05 SEP)'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _adminField(prizeCtrl, 'Prize ₹')),
                      const SizedBox(width: 8),
                      Expanded(child: _adminField(killCtrl, 'Per Kill ₹')),
                      const SizedBox(width: 8),
                      Expanded(child: _adminField(entryCtrl, 'Entry Fee ₹')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _adminField(slotsCtrl, 'Max Slots (50)'),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _createMatch,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('CREATE MATCH', style: TextStyle(fontWeight: FontWeight.w900)),
                      style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 7. MANAGE MATCHES
            const Text('MANAGE MATCHES (ROOM ID • PLAYERS • RESULT)', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
            const SizedBox(height: 10),
            ...appStore.matches.map((m) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${m.id} • ${m.game}', style: const TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 13)),
                        DropdownButton<String>(
                          value: m.status,
                          dropdownColor: kCardColor,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          items: ['UPCOMING', 'ONGOING', 'COMPLETED'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (v) => appStore.updateMatchStatus(m, v!),
                        ),
                      ],
                    ),
                    Text(m.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Text('Slots: ${m.joinedSlots}/${m.totalSlots} | Entry: ₹${m.entryFee.toStringAsFixed(0)} | Per Kill: ₹${m.perKill.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    if (m.roomId.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('Room: ${m.roomId} / Pass: ${m.roomPass}', style: const TextStyle(color: kGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    const SizedBox(height: 10),
                    Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showEditMatchDialog(m),
                              icon: const Icon(Icons.edit, size: 15),
                              label: const Text('EDIT', style: TextStyle(fontSize: 10)),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.amber, side: const BorderSide(color: Colors.amber), padding: const EdgeInsets.symmetric(horizontal: 4)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showRoomDialog(m),
                              icon: const Icon(Icons.key, size: 15),
                              label: const Text('ROOM ID', style: TextStyle(fontSize: 10)),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: kBorderColor), padding: const EdgeInsets.symmetric(horizontal: 4)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showResultDialog(m),
                              icon: const Icon(Icons.emoji_events, size: 15),
                              label: const Text('RESULT', style: TextStyle(fontSize: 10)),
                              style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 4)),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showPlayersListDialog(m),
                        icon: const Icon(Icons.group, size: 16),
                        label: Text('VIEW JOINED PLAYERS (${m.joinedPlayers.length}/${m.totalSlots})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(foregroundColor: kPurpleLight, side: BorderSide(color: kPurpleLight.withOpacity(0.6))),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _adminField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60, fontSize: 12),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
      ),
    );
  }
}

// ==================== FULL SCREEN ADD CASH ====================
class AddCashScreen extends StatefulWidget {
  const AddCashScreen({super.key});

  @override
  State<AddCashScreen> createState() => _AddCashScreenState();
}

class _AddCashScreenState extends State<AddCashScreen> {
  final amountCtrl = TextEditingController(text: '50');
  final utrCtrl = TextEditingController();
  double selectedAmount = 50;

  Future<void> _openUpiApp() async {
    final amt = double.tryParse(amountCtrl.text) ?? selectedAmount;
    if (amt < appStore.minDeposit || amt > appStore.maxDeposit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Amount ₹${appStore.minDeposit.toStringAsFixed(0)} se ₹${appStore.maxDeposit.toStringAsFixed(0)} ke beech hona chahiye'),
          backgroundColor: kRed,
        ),
      );
      return;
    }
    final upiUrl =
        'upi://pay?pa=${Uri.encodeComponent(appStore.adminUpiId)}&pn=Rank%20Rush&am=${amt.toStringAsFixed(2)}&cu=INR';
    try {
      final ok = await launchUrl(Uri.parse(upiUrl), mode: LaunchMode.externalApplication);
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('UPI App nahi mila! Niche QR scan karein ya UPI ID copy karein.'), backgroundColor: kRed),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('UPI App open nahi hua! QR scan karein ya UPI ID copy karein.'), backgroundColor: kRed),
        );
      }
    }
  }

  void _submitRequest() {
    final amt = double.tryParse(amountCtrl.text) ?? selectedAmount;
    final err = appStore.submitDepositRequest(amt, utrCtrl.text);
    if (err == null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deposit Request Submitted! Admin UTR verify karke coins add karega.'),
          backgroundColor: kGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: kRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final amt = double.tryParse(amountCtrl.text) ?? selectedAmount;
    final qrUrl =
        'https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=${Uri.encodeComponent("upi://pay?pa=${appStore.adminUpiId}&pn=RankRush&am=${amt.toStringAsFixed(0)}&cu=INR")}';

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('ADD CASH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. AMOUNT SELECTION
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('1. SELECT AMOUNT', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text('Min ₹${appStore.minDeposit.toStringAsFixed(0)} • Max ₹${appStore.maxDeposit.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [10, 20, 50, 100, 200, 500, 1000].map((v) {
                      final sel = selectedAmount == v.toDouble();
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedAmount = v.toDouble();
                            amountCtrl.text = v.toString();
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? kPurple : kBgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: sel ? kPurpleLight : kBorderColor),
                          ),
                          child: Text('₹$v', style: TextStyle(color: sel ? Colors.white : Colors.white70, fontWeight: FontWeight.bold)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    onChanged: (v) {
                      final d = double.tryParse(v);
                      if (d != null) setState(() => selectedAmount = d);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Enter Custom Amount (₹)',
                      labelStyle: TextStyle(color: Colors.white70),
                      prefixText: '₹ ',
                      prefixStyle: TextStyle(color: kGreen, fontSize: 18, fontWeight: FontWeight.bold),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. PAY VIA UPI APP / QR / UPI ID
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('2. PAYMENT (UPI APP / QR / UPI ID)', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _openUpiApp,
                      icon: const Icon(Icons.open_in_new, color: Colors.black),
                      label: Text(
                        'PAY ₹${amt.toStringAsFixed(0)} VIA UPI APP',
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Center(
                    child: Text('PhonePe / GPay / Paytm installed ho toh seedha khul jayega', style: TextStyle(color: Colors.white54, fontSize: 10)),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: kBorderColor),
                  const SizedBox(height: 12),
                  const Text('OR SCAN QR / COPY UPI ID', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Image.network(
                        qrUrl,
                        height: 190,
                        width: 190,
                        errorBuilder: (_, __, ___) => Container(
                          height: 190,
                          width: 190,
                          alignment: Alignment.center,
                          color: Colors.white,
                          child: const Text('QR Load Failed\nUse UPI ID below', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 11)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Scan to pay ₹${amt.toStringAsFixed(0)}',
                      style: const TextStyle(color: kGreen, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorderColor)),
                    child: Row(
                      children: [
                        const Text('Admin UPI ID: ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Expanded(
                          child: Text(
                            appStore.adminUpiId,
                            style: const TextStyle(color: kPurpleLight, fontWeight: FontWeight.bold, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: appStore.adminUpiId));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI ID Copied!')));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: kPurple, borderRadius: BorderRadius.circular(8)),
                            child: const Row(
                              children: [
                                Icon(Icons.copy, color: Colors.white, size: 14),
                                SizedBox(width: 4),
                                Text('COPY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. UTR / REF NO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('3. ENTER UTR / TRANSACTION ID', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  const Text('Payment karne ke baad Payment App me 12-digit UTR / Ref No. milega, wo yahan daalein.', style: TextStyle(color: Colors.white60, fontSize: 11)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: utrCtrl,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      labelText: 'UTR / Transaction ID',
                      labelStyle: TextStyle(color: Colors.white70),
                      hintText: 'e.g. 123456789012',
                      hintStyle: TextStyle(color: Colors.white30),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _submitRequest,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('SUBMIT DEPOSIT REQUEST', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
