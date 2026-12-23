import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyBavRb1Ks0osWgLud_T1HGiYhLFXflwwDo',
      appId: '1:328855026474:android:77f84ecd16d696bdd3bc53',
      messagingSenderId: '328855026474',
      projectId: 'rank-rush-8bc83',
      storageBucket: 'rank-rush-8bc83.firebasestorage.app',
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
  String docId = '';
  String id = '';
  String title = '';
  String game = 'FREE FIRE';
  String mode = 'BR SOLO';
  String time = '';
  double prize = 0;
  double perKill = 0;
  double entryFee = 0;
  int totalSlots = 50;
  int joinedSlots = 0;
  String roomId = '';
  String roomPass = '';
  String status = 'UPCOMING';
  String imageUrl = '';
  String rules = '1. No hacking / cheating\n2. No teaming in Solo\n3. Emulator not allowed\n4. Room ID match se 10 min pehle milega\n5. Screen record zaroor rakhein';
  List<String> joinedPlayers = [];
  List<String> joinedUids = [];
  Map<String, dynamic> declaredResults = {};

  MatchItem({
    this.docId = '',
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
    List<String>? joinedUids,
    Map<String, dynamic>? declaredResults,
  })  : joinedPlayers = joinedPlayers ?? [],
        joinedUids = joinedUids ?? [],
        declaredResults = declaredResults ?? {};

  Map<String, dynamic> toMap() => {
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
        'joinedUids': joinedUids,
        'declaredResults': declaredResults,
      };

  factory MatchItem.fromDoc(DocumentSnapshot doc) {
    final j = doc.data() as Map<String, dynamic>? ?? {};
    return MatchItem(
      docId: doc.id,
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
      joinedUids: List<String>.from(j['joinedUids'] ?? []),
      declaredResults: Map<String, dynamic>.from(j['declaredResults'] ?? {}),
    );
  }
}

class WalletTransaction {
  String docId, authUid, userIgn, type, status, date, remark;
  double amount;
  int timestamp;
  WalletTransaction({this.docId = '', required this.authUid, required this.userIgn, required this.type, required this.amount, required this.status, required this.date, required this.remark, this.timestamp = 0});
  Map<String, dynamic> toMap() => {'authUid': authUid, 'userIgn': userIgn, 'type': type, 'amount': amount, 'status': status, 'date': date, 'remark': remark, 'timestamp': timestamp};
  factory WalletTransaction.fromDoc(DocumentSnapshot doc) {
    final j = doc.data() as Map<String, dynamic>? ?? {};
    return WalletTransaction(docId: doc.id, authUid: j['authUid'] ?? '', userIgn: j['userIgn'] ?? '', type: j['type'] ?? 'DEPOSIT', amount: (j['amount'] ?? 0).toDouble(), status: j['status'] ?? 'SUCCESS', date: j['date'] ?? '', remark: j['remark'] ?? '', timestamp: j['timestamp'] ?? 0);
  }
}

class DepositRequest {
  String docId, authUid, userIgn, userUid, utr, status, date, txId;
  double amount;
  DepositRequest({this.docId = '', required this.authUid, required this.userIgn, required this.userUid, required this.amount, required this.utr, required this.status, required this.date, required this.txId});
  Map<String, dynamic> toMap() => {'authUid': authUid, 'userIgn': userIgn, 'userUid': userUid, 'amount': amount, 'utr': utr, 'status': status, 'date': date, 'txId': txId};
  factory DepositRequest.fromDoc(DocumentSnapshot doc) {
    final j = doc.data() as Map<String, dynamic>? ?? {};
    return DepositRequest(docId: doc.id, authUid: j['authUid'] ?? '', userIgn: j['userIgn'] ?? '', userUid: j['userUid'] ?? '', amount: (j['amount'] ?? 0).toDouble(), utr: j['utr'] ?? '', status: j['status'] ?? 'PENDING', date: j['date'] ?? '', txId: j['txId'] ?? '');
  }
}

class WithdrawRequest {
  String docId, authUid, userIgn, userUid, upiId, status, date, txId;
  double amount;
  WithdrawRequest({this.docId = '', required this.authUid, required this.userIgn, required this.userUid, required this.amount, required this.upiId, required this.status, required this.date, required this.txId});
  Map<String, dynamic> toMap() => {'authUid': authUid, 'userIgn': userIgn, 'userUid': userUid, 'amount': amount, 'upiId': upiId, 'status': status, 'date': date, 'txId': txId};
  factory WithdrawRequest.fromDoc(DocumentSnapshot doc) {
    final j = doc.data() as Map<String, dynamic>? ?? {};
    return WithdrawRequest(docId: doc.id, authUid: j['authUid'] ?? '', userIgn: j['userIgn'] ?? '', userUid: j['userUid'] ?? '', amount: (j['amount'] ?? 0).toDouble(), upiId: j['upiId'] ?? '', status: j['status'] ?? 'PENDING', date: j['date'] ?? '', txId: j['txId'] ?? '');
  }
}

// ==================== GLOBAL STORE (FIREBASE ONLINE SYNC) ====================
class RankRushStore extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final List<StreamSubscription> _subs = [];

  bool isLoggedIn = false;
  String authUid = '';
  String currentIgn = 'PLAYER';
  String currentPhone = '';
  String currentUid = ''; // Free Fire UID

  double deposit = 0, winnings = 0;
  int playedCount = 0, userKills = 0;

  String noticeText = 'Notice: Room ID & Password match se 10 minute pehle milega. Support 24/7 active.';
  String adminUpiId = 'rankrush@upi';
  String adminQrUrl = '';
  double minDeposit = 10, maxDeposit = 10000, minWithdraw = 10, maxWithdraw = 10000;
  String adminPin = '1234';
  String supportWhatsapp = '919876543210';
  String supportTelegram = 'https://t.me/rankrush';
  String supportEmail = 'support@rankrush.com';

  List<MatchItem> matches = [];
  List<Map<String, dynamic>> weeklyLeaderboard = [];
  List<Map<String, dynamic>> monthlyLeaderboard = [];
  List<WalletTransaction> transactions = [];
  List<DepositRequest> depositRequests = [];
  List<WithdrawRequest> withdrawRequests = [];
  List<Map<String, dynamic>> allUsers = [];

  static const String masterAdminPhone = '7855814541';
  bool get isAdmin => currentPhone.trim() == masterAdminPhone;

  int currentTabIndex = 0;
  void setTab(int i) { currentTabIndex = i; notifyListeners(); }

  double get totalBalance => deposit + winnings;

  String _nowStr() {
    final n = DateTime.now();
    return '${n.day.toString().padLeft(2, '0')}/${n.month.toString().padLeft(2, '0')}/${n.year} ${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
  }

  Future<void> init() async {
    final user = _auth.currentUser;
    if (user != null) {
      await _bindUser(user.uid);
      if (isLoggedIn) _startListeners();
    }
  }

  Future<void> _bindUser(String uid) async {
    authUid = uid;
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      final d = doc.data()!;
      currentIgn = d['name'] ?? 'PLAYER';
      currentPhone = d['phone'] ?? '';
      currentUid = d['ffUid'] ?? '';
      deposit = (d['deposit'] ?? 0).toDouble();
      winnings = (d['winnings'] ?? 0).toDouble();
      playedCount = d['playedCount'] ?? 0;
      userKills = d['userKills'] ?? 0;
      isLoggedIn = true;
    } else {
      isLoggedIn = false;
    }
    notifyListeners();
  }

  String _phoneToEmail(String phone) {
    final clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return '$clean@rankrush.app';
  }

  Future<String?> loginUser(String phone, String password) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.length < 10) return 'Enter valid 10-digit phone number';
    if (password.trim().length < 6) return 'Password kam se kam 6 characters ka hona chahiye';
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: _phoneToEmail(cleanPhone),
        password: password.trim(),
      );
      await _bindUser(cred.user!.uid);
      if (!isLoggedIn) {
        return 'Account data nahi mila. Kripya Register karein.';
      }
      _startListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential' || e.code == 'wrong-password') {
        return 'Galat Phone Number ya Password! Agar naya user hain toh pehle Register karein.';
      }
      return 'Login failed: ${e.message}';
    } catch (e) {
      return 'Login failed: $e';
    }
  }

  Future<String?> registerUser(String name, String phone, String ffUid, String password) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (name.trim().isEmpty) return 'Player Name likhein';
    if (cleanPhone.length < 10) return 'Enter valid 10-digit phone number';
    if (ffUid.trim().isEmpty) return 'Free Fire UID likhein';
    if (password.trim().length < 6) return 'Password kam se kam 6 characters ka hona chahiye';
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: _phoneToEmail(cleanPhone),
        password: password.trim(),
      );
      final uid = cred.user!.uid;
      final docRef = _db.collection('users').doc(uid);
      await docRef.set({
        'uid': uid,
        'name': name.trim(),
        'phone': cleanPhone,
        'ffUid': ffUid.trim(),
        'deposit': 0.0,
        'winnings': 0.0,
        'playedCount': 0,
        'userKills': 0,
        'createdAt': _nowStr(),
      });
      await _bindUser(uid);
      _startListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'Ye Phone Number pehle se registered hai! Login tab se login karein.';
      }
      return 'Register failed: ${e.message}';
    } catch (e) {
      return 'Register failed: $e';
    }
  }

  Future<String?> changePassword(String oldPass, String newPass) async {
    if (newPass.trim().length < 6) return 'New password kam se kam 6 characters ka hona chahiye';
    final user = _auth.currentUser;
    if (user == null || user.email == null) return 'User not logged in';
    try {
      final cred = EmailAuthProvider.credential(email: user.email!, password: oldPass.trim());
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPass.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') return 'Purana password galat hai!';
      return 'Password change failed: ${e.message}';
    } catch (e) {
      return 'Password change failed: $e';
    }
  }

  Future<void> logout() async {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    await _auth.signOut();
    isLoggedIn = false;
    authUid = '';
    currentIgn = 'PLAYER';
    currentPhone = '';
    currentUid = '';
    deposit = 0;
    winnings = 0;
    playedCount = 0;
    userKills = 0;
    transactions = [];
    notifyListeners();
  }

    void _startListeners() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();

    // Users
    _subs.add(_db.collection('users').snapshots().listen((snap) {
      allUsers = snap.docs.map((d) {
        final m = d.data();
        m['docId'] = d.id;
        return m;
      }).toList();
      for (final u in allUsers) {
        if (u['docId'] == authUid) {
          currentIgn = u['name'] ?? currentIgn;
          currentPhone = u['phone'] ?? currentPhone;
          currentUid = u['ffUid'] ?? currentUid;
          deposit = (u['deposit'] ?? 0).toDouble();
          winnings = (u['winnings'] ?? 0).toDouble();
          playedCount = u['playedCount'] ?? 0;
          userKills = u['userKills'] ?? 0;
        }
      }
      notifyListeners();
    }));

    // Matches
    _subs.add(_db.collection('matches').snapshots().listen((snap) {
      matches = snap.docs.map((d) => MatchItem.fromDoc(d)).toList();
      matches.sort((a, b) {
        int na = int.tryParse(a.id.replaceAll('#', '')) ?? 0;
        int nb = int.tryParse(b.id.replaceAll('#', '')) ?? 0;
        return nb.compareTo(na);
      });
      notifyListeners();
    }));

    // Global Settings
    _subs.add(_db.collection('settings').doc('global').snapshots().listen((doc) {
      if (!doc.exists) return;
      final d = doc.data()!;
      noticeText = d['noticeText'] ?? noticeText;
      adminUpiId = d['adminUpiId'] ?? adminUpiId;
      adminQrUrl = d['adminQrUrl'] ?? adminQrUrl;
      minDeposit = (d['minDeposit'] ?? 10).toDouble();
      maxDeposit = (d['maxDeposit'] ?? 10000).toDouble();
      minWithdraw = (d['minWithdraw'] ?? 10).toDouble();
      maxWithdraw = (d['maxWithdraw'] ?? 10000).toDouble();
      adminPin = (d['adminPin'] ?? '1234').toString();
      supportWhatsapp = d['supportWhatsapp'] ?? supportWhatsapp;
      supportTelegram = d['supportTelegram'] ?? supportTelegram;
      supportEmail = d['supportEmail'] ?? supportEmail;
      weeklyLeaderboard = List<Map<String, dynamic>>.from(d['weeklyLeaderboard'] ?? []);
      monthlyLeaderboard = List<Map<String, dynamic>>.from(d['monthlyLeaderboard'] ?? []);
      notifyListeners();
    }));

    // Deposit Requests
    _subs.add(_db.collection('deposit_requests').snapshots().listen((snap) {
      depositRequests = snap.docs.map((d) => DepositRequest.fromDoc(d)).toList();
      notifyListeners();
    }));

    // Withdraw Requests
    _subs.add(_db.collection('withdraw_requests').snapshots().listen((snap) {
      withdrawRequests = snap.docs.map((d) => WithdrawRequest.fromDoc(d)).toList();
      notifyListeners();
    }));

    // Transactions (current user)
    _subs.add(_db.collection('transactions').where('authUid', isEqualTo: authUid).snapshots().listen((snap) {
      transactions = snap.docs.map((d) => WalletTransaction.fromDoc(d)).toList();
      transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      notifyListeners();
    }));
  }

  Future<void> updatePaymentSettings({required String upi, required String qrUrl, required double minDep, required double maxDep, required double minWd, required double maxWd}) async {
    await _db.collection('settings').doc('global').set({
      'noticeText': noticeText,
      'adminUpiId': upi.trim(),
      'adminQrUrl': qrUrl.trim(),
      'minDeposit': minDep,
      'maxDeposit': maxDep,
      'minWithdraw': minWd,
      'maxWithdraw': maxWd,
      'weeklyLeaderboard': weeklyLeaderboard,
      'monthlyLeaderboard': monthlyLeaderboard,
    }, SetOptions(merge: true));
  }

  Future<String?> submitDepositRequest(double amount, String utr) async {
    if (amount < minDeposit || amount > maxDeposit) return 'Amount ₹${minDeposit.toStringAsFixed(0)} se ₹${maxDeposit.toStringAsFixed(0)} ke beech hona chahiye';
    if (utr.trim().length < 6) return 'Enter valid UTR / Transaction ID';
    final ts = DateTime.now().millisecondsSinceEpoch;
    final txId = 'TX$ts';
    final now = _nowStr();
    await _db.collection('deposit_requests').add(DepositRequest(authUid: authUid, userIgn: currentIgn, userUid: currentUid, amount: amount, utr: utr.trim(), status: 'PENDING', date: now, txId: txId).toMap());
    await _db.collection('transactions').doc(txId).set(WalletTransaction(authUid: authUid, userIgn: currentIgn, type: 'DEPOSIT', amount: amount, status: 'PENDING', date: now, remark: 'UTR: ${utr.trim()} (Pending Approval)', timestamp: ts).toMap());
    return null;
  }

  Future<void> approveDepositRequest(DepositRequest req) async {
    if (req.status != 'PENDING') return;
    await _db.collection('deposit_requests').doc(req.docId).update({'status': 'APPROVED'});
    await _db.collection('users').doc(req.authUid).update({'deposit': FieldValue.increment(req.amount)});
    if (req.txId.isNotEmpty) {
      try {
        await _db.collection('transactions').doc(req.txId).update({'status': 'SUCCESS', 'remark': 'Deposit Approved (UTR: ${req.utr})'});
        return;
      } catch (_) {}
    }
    await _db.collection('transactions').add(WalletTransaction(authUid: req.authUid, userIgn: req.userIgn, type: 'DEPOSIT', amount: req.amount, status: 'SUCCESS', date: _nowStr(), remark: 'Deposit Approved (UTR: ${req.utr})', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
  }

  Future<void> rejectDepositRequest(DepositRequest req) async {
    if (req.status != 'PENDING') return;
    await _db.collection('deposit_requests').doc(req.docId).update({'status': 'REJECTED'});
    if (req.txId.isNotEmpty) {
      try {
        await _db.collection('transactions').doc(req.txId).update({'status': 'REJECTED', 'remark': 'Deposit Rejected (UTR: ${req.utr})'});
        return;
      } catch (_) {}
    }
    await _db.collection('transactions').add(WalletTransaction(authUid: req.authUid, userIgn: req.userIgn, type: 'DEPOSIT', amount: req.amount, status: 'REJECTED', date: _nowStr(), remark: 'Deposit Rejected (UTR: ${req.utr})', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
  }

  Future<String?> submitWithdrawRequest(double amount, String upiId) async {
    if (amount < minWithdraw || amount > maxWithdraw) return 'Amount ₹${minWithdraw.toStringAsFixed(0)} se ₹${maxWithdraw.toStringAsFixed(0)} ke beech hona chahiye';
    if (upiId.trim().isEmpty || !upiId.contains('@')) return 'Enter valid UPI ID (e.g. name@upi)';
    if (totalBalance < amount) return 'Insufficient Balance! Available: ₹${totalBalance.toStringAsFixed(0)}';
    final ts = DateTime.now().millisecondsSinceEpoch;
    final txId = 'TX$ts';
    final now = _nowStr();
    if (winnings >= amount) {
      await _db.collection('users').doc(authUid).update({'winnings': FieldValue.increment(-amount)});
    } else {
      double rem = amount - winnings;
      await _db.collection('users').doc(authUid).update({'winnings': 0.0, 'deposit': FieldValue.increment(-rem)});
    }
    await _db.collection('withdraw_requests').add(WithdrawRequest(authUid: authUid, userIgn: currentIgn, userUid: currentUid, amount: amount, upiId: upiId.trim(), status: 'PENDING', date: now, txId: txId).toMap());
    await _db.collection('transactions').doc(txId).set(WalletTransaction(authUid: authUid, userIgn: currentIgn, type: 'WITHDRAW', amount: amount, status: 'PENDING', date: now, remark: 'To UPI: ${upiId.trim()}', timestamp: ts).toMap());
    return null;
  }

  Future<void> markWithdrawPaid(WithdrawRequest req) async {
    if (req.status != 'PENDING') return;
    await _db.collection('withdraw_requests').doc(req.docId).update({'status': 'PAID'});
    if (req.txId.isNotEmpty) {
      try {
        await _db.collection('transactions').doc(req.txId).update({'status': 'SUCCESS', 'remark': 'Withdraw Paid to ${req.upiId}'});
        return;
      } catch (_) {}
    }
    await _db.collection('transactions').add(WalletTransaction(authUid: req.authUid, userIgn: req.userIgn, type: 'WITHDRAW', amount: req.amount, status: 'SUCCESS', date: _nowStr(), remark: 'Withdraw Paid to ${req.upiId}', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
  }

  Future<void> rejectWithdrawRequest(WithdrawRequest req) async {
    if (req.status != 'PENDING') return;
    await _db.collection('withdraw_requests').doc(req.docId).update({'status': 'REJECTED'});
    await _db.collection('users').doc(req.authUid).update({'deposit': FieldValue.increment(req.amount)});
    if (req.txId.isNotEmpty) {
      try {
        await _db.collection('transactions').doc(req.txId).update({'status': 'REJECTED', 'remark': 'Withdraw Rejected & Refunded'});
        return;
      } catch (_) {}
    }
    await _db.collection('transactions').add(WalletTransaction(authUid: req.authUid, userIgn: req.userIgn, type: 'WITHDRAW', amount: req.amount, status: 'REJECTED', date: _nowStr(), remark: 'Withdraw Rejected & Refunded', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
  }

  Future<bool> joinMatch(MatchItem match, String uid, String ign) async {
    if (match.joinedSlots >= match.totalSlots) return false;
    if (totalBalance < match.entryFee) return false;
    if (match.joinedUids.contains(authUid)) return false;

    if (winnings >= match.entryFee) {
      await _db.collection('users').doc(authUid).update({'winnings': FieldValue.increment(-match.entryFee), 'playedCount': FieldValue.increment(1), 'name': ign, 'ffUid': uid});
    } else {
      double rem = match.entryFee - winnings;
      await _db.collection('users').doc(authUid).update({'winnings': 0.0, 'deposit': FieldValue.increment(-rem), 'playedCount': FieldValue.increment(1), 'name': ign, 'ffUid': uid});
    }

    await _db.collection('matches').doc(match.docId).update({
      'joinedSlots': FieldValue.increment(1),
      'joinedPlayers': FieldValue.arrayUnion(['$ign ($uid)']),
      'joinedUids': FieldValue.arrayUnion([authUid]),
    });

    await _db.collection('transactions').add(WalletTransaction(authUid: authUid, userIgn: ign, type: 'MATCH_ENTRY', amount: match.entryFee, status: 'SUCCESS', date: _nowStr(), remark: 'Entry Fee for Match ${match.id}', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
    return true;
  }

  Future<void> createMatch({required String title, required String game, required String mode, required String time, required double prize, required double perKill, required double entryFee, required String imageUrl, int totalSlots = 50}) async {
    int nextNum = 1;
    for (final m in matches) {
      int? n = int.tryParse(m.id.replaceAll('#', ''));
      if (n != null && n >= nextNum) nextNum = n + 1;
    }
    await _db.collection('matches').add(MatchItem(id: '#$nextNum', title: title, game: game, mode: mode, time: time, prize: prize, perKill: perKill, entryFee: entryFee, imageUrl: imageUrl, totalSlots: totalSlots).toMap());
  }

  Future<void> updateMatch(MatchItem match, {required String title, required String game, required String mode, required String time, required double prize, required double perKill, required double entryFee, required String imageUrl, required int totalSlots}) async {
    await _db.collection('matches').doc(match.docId).update({'title': title, 'game': game, 'mode': mode, 'time': time, 'prize': prize, 'perKill': perKill, 'entryFee': entryFee, 'imageUrl': imageUrl, 'totalSlots': totalSlots});
  }

  Future<void> updateMatchPerKill(MatchItem match, double newPerKill) async {
    match.perKill = newPerKill;
    await _db.collection('matches').doc(match.docId).update({'perKill': newPerKill});
    notifyListeners();
  }

  Future<void> updateRoomDetails(MatchItem match, String roomId, String roomPass) async {
    await _db.collection('matches').doc(match.docId).update({'roomId': roomId, 'roomPass': roomPass});
  }

  Future<void> updateMatchStatus(MatchItem match, String status) async {
    await _db.collection('matches').doc(match.docId).update({'status': status});
  }

  Future<void> updateNotice(String newNotice) async {
    noticeText = newNotice.trim();
    await _db.collection('settings').doc('global').set({'noticeText': noticeText}, SetOptions(merge: true));
  }

  Future<void> adjustWalletForUser(String targetAuthUid, {double addDeposit = 0, double addWinnings = 0}) async {
    if (addDeposit != 0) {
      await _db.collection('users').doc(targetAuthUid).update({'deposit': FieldValue.increment(addDeposit)});
      await _db.collection('transactions').add(WalletTransaction(authUid: targetAuthUid, userIgn: 'PLAYER', type: 'ADMIN_ADJUST', amount: addDeposit.abs(), status: 'SUCCESS', date: _nowStr(), remark: '${addDeposit > 0 ? '+' : '-'} ₹${addDeposit.abs().toStringAsFixed(0)} Deposit (Admin)', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
    }
    if (addWinnings != 0) {
      await _db.collection('users').doc(targetAuthUid).update({'winnings': FieldValue.increment(addWinnings)});
      await _db.collection('transactions').add(WalletTransaction(authUid: targetAuthUid, userIgn: 'PLAYER', type: 'ADMIN_ADJUST', amount: addWinnings.abs(), status: 'SUCCESS', date: _nowStr(), remark: '${addWinnings > 0 ? '+' : '-'} ₹${addWinnings.abs().toStringAsFixed(0)} Winnings (Admin)', timestamp: DateTime.now().millisecondsSinceEpoch).toMap());
    }
  }


  List<MatchItem> get myMatches {
    return matches.where((m) => m.joinedUids.contains(authUid)).toList();
  }

  int get pendingMyMatchesCount {
    return myMatches.where((m) => m.status == 'UPCOMING' || m.status == 'ONGOING').length;
  }

  String get myReferralCode {
    final base = currentUid.trim().isNotEmpty ? currentUid.trim() : (authUid.length >= 6 ? authUid.substring(0, 6) : authUid);
    return 'RR-${base.toUpperCase()}';
  }

  Future<void> updateProfileInfo({required String name, required String phone, required String ffUid}) async {
    if (authUid.isEmpty) return;
    currentIgn = name.trim();
    currentPhone = phone.trim();
    currentUid = ffUid.trim();
    await _db.collection('users').doc(authUid).update({
      'name': name.trim(),
      'phone': phone.trim(),
      'ffUid': ffUid.trim(),
    });
    notifyListeners();
  }

  Future<void> updateAdminSettings({
    required String pin,
    required String whatsapp,
    required String telegram,
    required String email,
  }) async {
    adminPin = pin.trim().isEmpty ? '1234' : pin.trim();
    supportWhatsapp = whatsapp.trim();
    supportTelegram = telegram.trim();
    supportEmail = email.trim();
    await _db.collection('settings').doc('global').set({
      'adminPin': adminPin,
      'supportWhatsapp': supportWhatsapp,
      'supportTelegram': supportTelegram,
      'supportEmail': supportEmail,
    }, SetOptions(merge: true));
    notifyListeners();
  }

  Future<void> cancelAndRefundMatch(MatchItem m) async {
    for (final uid in m.joinedUids) {
      await _db.collection('users').doc(uid).update({
        'deposit': FieldValue.increment(m.entryFee),
        'playedCount': FieldValue.increment(-1),
      });
      await _db.collection('transactions').add(WalletTransaction(
        authUid: uid, userIgn: 'PLAYER', type: 'MATCH_REFUND', amount: m.entryFee, status: 'SUCCESS', date: _nowStr(),
        remark: 'Refund for Cancelled Match ${m.id}', timestamp: DateTime.now().millisecondsSinceEpoch,
      ).toMap());
    }
    await _db.collection('matches').doc(m.docId).update({'status': 'CANCELLED', 'roomId': '', 'roomPass': ''});
    m.status = 'CANCELLED';
    m.roomId = '';
    m.roomPass = '';
    notifyListeners();
  }

  Future<void> declareMatchResult({
    required MatchItem match,
    required String playerKey,
    required String playerName,
    required String playerFfUid,
    required int kills,
    required double prizeMoney,
    required bool isWeekly,
  }) async {
    final oldRes = match.declaredResults[playerKey];
    final int prevKills = oldRes != null ? ((oldRes['kills'] ?? 0) as num).toInt() : 0;
    final double prevPrize = oldRes != null ? ((oldRes['prize'] ?? 0) as num).toDouble() : 0.0;
    final int deltaKills = kills - prevKills;
    final double deltaPrize = prizeMoney - prevPrize;

    final list = List<Map<String, dynamic>>.from(isWeekly ? weeklyLeaderboard : monthlyLeaderboard);
    bool found = false;
    for (final p in list) {
      if (p['name'].toString().toUpperCase() == playerName.toUpperCase()) {
        int curKills = (p['kills'] as int);
        int newKills = curKills + deltaKills;
        if (newKills < 0) newKills = 0;
        p['kills'] = newKills;
        if (oldRes == null) p['matches'] = (p['matches'] as int) + 1;
        int curWon = int.tryParse(p['won'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        int newWon = curWon + deltaPrize.round();
        if (newWon < 0) newWon = 0;
        p['won'] = '₹$newWon';
        found = true;
        break;
      }
    }
    if (!found && (kills > 0 || prizeMoney > 0)) {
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

    await _db.collection('settings').doc('global').set({
      if (isWeekly) 'weeklyLeaderboard': list else 'monthlyLeaderboard': list,
    }, SetOptions(merge: true));

    Map<String, dynamic>? targetUser;
    for (final u in allUsers) {
      if (playerFfUid.trim().isNotEmpty && (u['ffUid'] ?? '').toString().trim() == playerFfUid.trim()) {
        targetUser = u;
        break;
      }
    }
    if (targetUser == null) {
      for (final u in allUsers) {
        if ((u['name'] ?? '').toString().toUpperCase() == playerName.toUpperCase()) {
          targetUser = u;
          break;
        }
      }
    }

    if (targetUser != null && (deltaKills != 0 || deltaPrize != 0)) {
      final targetDocId = targetUser['docId'];
      final Map<String, dynamic> upd = {};
      if (deltaKills != 0) upd['userKills'] = FieldValue.increment(deltaKills);
      if (deltaPrize != 0) upd['winnings'] = FieldValue.increment(deltaPrize);
      await _db.collection('users').doc(targetDocId).update(upd);

      if (deltaPrize != 0) {
        await _db.collection('transactions').add(WalletTransaction(
          authUid: targetDocId,
          userIgn: playerName,
          type: 'PRIZE',
          amount: deltaPrize.abs(),
          status: 'SUCCESS',
          date: _nowStr(),
          remark: deltaPrize > 0
              ? 'Match ${match.id} Prize ($kills Kills × ₹${match.perKill.toStringAsFixed(0)})'
              : 'Match ${match.id} Prize Adjusted (-₹${deltaPrize.abs().toStringAsFixed(0)})',
          timestamp: DateTime.now().millisecondsSinceEpoch,
        ).toMap());
      }
    }

    final newMap = Map<String, dynamic>.from(match.declaredResults);
    newMap[playerKey] = {
      'kills': kills,
      'prize': prizeMoney,
      'ign': playerName,
      'ffUid': playerFfUid,
      'perKill': match.perKill,
      'updatedAt': _nowStr(),
    };
    await _db.collection('matches').doc(match.docId).update({'declaredResults': newMap});
    match.declaredResults[playerKey] = newMap[playerKey];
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
      title: 'Rank Rush', debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark, scaffoldBackgroundColor: kBgColor, primaryColor: kPurple,
        fontFamily: 'sans-serif',
        colorScheme: const ColorScheme.dark(primary: kPurple, secondary: kGreen, surface: kCardColor),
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
  late Animation<double> _scaleAnim, _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => appStore.isLoggedIn ? const MainShell() : const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ));
    });
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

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
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    color: kCardColor, shape: BoxShape.circle, border: Border.all(color: kPurpleLight, width: 3),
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
                const SizedBox(width: 140, child: LinearProgressIndicator(minHeight: 3, backgroundColor: kBorderColor, valueColor: AlwaysStoppedAnimation<Color>(kPurpleLight))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== LOGIN / REGISTER SCREEN ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final ffUidCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  bool isRegister = true;

  Future<void> _submit() async {
    setState(() => loading = true);
    String? err;
    if (isRegister) {
      err = await appStore.registerUser(
        nameCtrl.text,
        phoneCtrl.text,
        ffUidCtrl.text,
        passCtrl.text,
      );
    } else {
      err = await appStore.loginUser(phoneCtrl.text, passCtrl.text);
    }
    if (!mounted) return;
    setState(() => loading = false);
    if (err == null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: kRed));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(color: kCardColor, shape: BoxShape.circle, border: Border.all(color: kPurpleLight, width: 2.5), boxShadow: [BoxShadow(color: kPurple.withOpacity(0.5), blurRadius: 20)]),
                  child: const Icon(Icons.local_fire_department, color: kPurpleLight, size: 44),
                ),
              ),
              const SizedBox(height: 18),
              const Center(child: Text('WELCOME TO RANK RUSH', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1))),
              const SizedBox(height: 6),
              const Center(child: Text('Login ya naya account banayein', style: TextStyle(color: Colors.white54, fontSize: 12))),
              const SizedBox(height: 20),

              // Toggle Login / Register
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorderColor)),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isRegister = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(color: !isRegister ? kPurple : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                          child: Center(child: Text('LOGIN', style: TextStyle(color: !isRegister ? Colors.white : Colors.white60, fontWeight: FontWeight.w900, fontSize: 12))),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isRegister = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(color: isRegister ? kPurple : Colors.transparent, borderRadius: BorderRadius.circular(10)),
                          child: Center(child: Text('REGISTER', style: TextStyle(color: isRegister ? Colors.white : Colors.white60, fontWeight: FontWeight.w900, fontSize: 12))),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (isRegister) ...[
                _field(nameCtrl, 'Player Name (In-Game Name)', Icons.person),
                const SizedBox(height: 12),
              ],
              _field(phoneCtrl, 'Phone Number (10 digits)', Icons.phone, TextInputType.phone),
              const SizedBox(height: 12),
              if (isRegister) ...[
                _field(ffUidCtrl, 'Free Fire UID', Icons.numbers, TextInputType.number),
                const SizedBox(height: 12),
              ],
              _field(passCtrl, 'Password (min 6 chars)', Icons.lock_outline, TextInputType.text, true),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: loading ? null : _submit,
                  style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      : Text(isRegister ? 'CREATE ACCOUNT' : 'LOGIN', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 1)),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  isRegister
                      ? 'Phone Number + Password se account banega, jo baad me kisi bhi phone me recover ho sakega.'
                      : 'Apna registered Phone Number aur Password daalein.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon, [TextInputType type = TextInputType.text, bool obscure = false]) {
    return TextField(
      controller: c,
      keyboardType: type,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: kPurpleLight, size: 20),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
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
  int get _currentIndex => appStore.currentTabIndex;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        final screens = [
          HomeScreen(),
          GameScreen(),
          LeaderboardScreen(),
          WalletScreen(),
          ProfileScreen(),
        ];
        return Scaffold(
          backgroundColor: kBgColor,
          body: SafeArea(
            child: Column(
              children: [
                RankRushHeader(),
                Expanded(child: IndexedStack(index: _currentIndex, children: screens)),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(color: Color(0xFF0A0A0E), border: Border(top: BorderSide(color: kBorderColor, width: 1))),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => appStore.setTab(index),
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
            width: 42, height: 42,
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
          _buildQuickActions(context),
          const SizedBox(height: 20),
          _buildStatsStrip(),
          const SizedBox(height: 20),
          const Text('LIVE & UPCOMING MATCHES', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
          const SizedBox(height: 10),
          if (upcoming.isEmpty)
            Container(
              width: double.infinity, padding: const EdgeInsets.all(24),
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
            width: 44, height: 44,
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
                Text(appStore.currentUid.isEmpty ? 'Free Fire UID Not Linked' : 'UID: ${appStore.currentUid} ✓', style: TextStyle(color: appStore.currentUid.isEmpty ? Colors.white54 : kGreen, fontSize: 11, fontWeight: FontWeight.w600)),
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
      width: double.infinity, padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(colors: [Color(0xFF3B0764), Color(0xFF121216)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: kPurple.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(6)), child: const Text('FEATURED TOURNAMENT', style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          const Text('WIN BIG PRIZES\nEVERY DAY!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.1)),
          const SizedBox(height: 8),
          const Text('50 Players • Per Kill ₹15 • Instant Withdraw', style: TextStyle(color: Color(0xFFD1D5DB), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {'icon': Icons.sports_esports, 'label': 'My Matches', 'color': kPurpleLight},
      {'icon': Icons.add_card, 'label': 'Add Cash', 'color': kGreen},
      {'icon': Icons.emoji_events, 'label': 'Leaderboard', 'color': Colors.amber},
      {'icon': Icons.help_outline, 'label': 'Support', 'color': kBlue},
    ];
    return Row(
      children: actions.map((a) {
        return Expanded(
          child: GestureDetector(
            onTap: () {
              if (a['label'] == 'Add Cash') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCashScreen()));
              } else if (a['label'] == 'My Matches') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMatchesScreen()));
              } else if (a['label'] == 'Leaderboard') {
                appStore.setTab(2);
              } else if (a['label'] == 'Support') {
                showSupportDialog(context);
              }
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
              child: Column(
                children: [
                  Icon(a['icon'] as IconData, color: a['color'] as Color, size: 24),
                  const SizedBox(height: 6),
                  Text(a['label'] as String, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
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
      width: double.infinity, padding: const EdgeInsets.all(14),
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
      width: double.infinity, padding: const EdgeInsets.all(14),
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

String getDirectImageUrl(String rawUrl) {
  String url = rawUrl.trim();
  if (url.isEmpty) return '';
  if (url.contains('drive.google.com') || url.contains('docs.google.com')) {
    final match1 = RegExp(r'/file/d/([a-zA-Z0-9_-]+)').firstMatch(url);
    final match2 = RegExp(r'[?&]id=([a-zA-Z0-9_-]+)').firstMatch(url);
    final match3 = RegExp(r'/d/([a-zA-Z0-9_-]+)').firstMatch(url);
    final id = match1?.group(1) ?? match2?.group(1) ?? match3?.group(1);
    if (id != null && id.isNotEmpty) {
      return 'https://drive.google.com/thumbnail?id=$id&sz=w1200';
    }
  }
  return url;
}

Widget _buildMatchBanner(MatchItem m, {double height = 150}) {
  return Container(
    height: height, width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF2E1065), Color(0xFF7E22CE), Color(0xFF1E1B4B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (m.imageUrl.trim().isNotEmpty)
          Image.network(
            getDirectImageUrl(m.imageUrl),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image, color: Colors.white24, size: 40),
            ),
          ),
        Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(0.65), Colors.black.withOpacity(0.15), Colors.black.withOpacity(0.65)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
        Positioned(top: 10, left: 14, child: Text(m.game, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: 1, shadows: [Shadow(color: Colors.black, blurRadius: 6)]))),
        Positioned(top: 10, right: 14, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(6)), child: Text(m.status, style: const TextStyle(color: kGreen, fontSize: 10, fontWeight: FontWeight.bold)))),
      ],
    ),
  );
}

// ==================== DIALOGS ====================
void showJoinMatchDialog(BuildContext context, MatchItem m) {
  final uidCtrl = TextEditingController(text: appStore.currentUid);
  final ignCtrl = TextEditingController(text: appStore.currentIgn == 'PLAYER' ? '' : appStore.currentIgn);
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCardColor,
      title: Text('Join ${m.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Entry Fee: ₹${m.entryFee.toStringAsFixed(0)} | Slots: ${m.joinedSlots}/${m.totalSlots}', style: const TextStyle(color: kPurpleLight, fontSize: 12)),
          const SizedBox(height: 12),
          TextField(controller: uidCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Free Fire UID', labelStyle: TextStyle(color: Colors.white70))),
          const SizedBox(height: 8),
          TextField(controller: ignCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'In-Game Name', labelStyle: TextStyle(color: Colors.white70))),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kPurple),
          onPressed: () async {
            final uid = uidCtrl.text.trim(), ign = ignCtrl.text.trim();
            if (uid.isEmpty || ign.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter UID & IGN!'), backgroundColor: kRed)); return; }
            bool ok = await appStore.joinMatch(m, uid, ign);
            if (!context.mounted) return;
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Match Joined! Slots: ${m.joinedSlots}/${m.totalSlots}' : 'Failed: Already Joined / Slots Full / Low Balance!'), backgroundColor: ok ? kGreen : kRed));
          },
          child: const Text('CONFIRM JOIN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

void showSupportDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCardColor,
      title: const Text('SUPPORT 24/7', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.chat, color: kGreen),
            title: const Text('WhatsApp Support', style: TextStyle(color: Colors.white, fontSize: 13)),
            subtitle: Text(appStore.supportWhatsapp, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            onTap: () async {
              final url = 'https://wa.me/${appStore.supportWhatsapp.replaceAll(RegExp(r'[^0-9]'), '')}';
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.send, color: kBlue),
            title: const Text('Telegram Channel', style: TextStyle(color: Colors.white, fontSize: 13)),
            subtitle: Text(appStore.supportTelegram, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            onTap: () async {
              if (appStore.supportTelegram.isNotEmpty && await canLaunchUrl(Uri.parse(appStore.supportTelegram))) {
                await launchUrl(Uri.parse(appStore.supportTelegram), mode: LaunchMode.externalApplication);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.email, color: Colors.amber),
            title: const Text('Email Support', style: TextStyle(color: Colors.white, fontSize: 13)),
            subtitle: Text(appStore.supportEmail, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            onTap: () async {
              final url = 'mailto:${appStore.supportEmail}';
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url));
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(color: Colors.white54))),
      ],
    ),
  );
}

void showRulesDialog(BuildContext context, MatchItem m) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCardColor,
      title: Text('Rules - ${m.id}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      content: Text(m.rules, style: const TextStyle(color: Colors.white70, height: 1.5)),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kPurple), onPressed: () => Navigator.pop(ctx), child: const Text('OK', style: TextStyle(color: Colors.white)))],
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
  String selectedGame = 'ALL GAMES', selectedStatus = 'UPCOMING';
  final List<String> games = ['ALL GAMES'];

  @override
  Widget build(BuildContext context) {
    final filtered = appStore.matches.where((m) => (selectedGame == 'ALL GAMES' || m.game == selectedGame) && m.status == selectedStatus).toList();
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
                child: Row(children: [const Icon(Icons.emoji_events, color: kPurpleLight, size: 16), const SizedBox(width: 6), Text('${appStore.matches.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))]),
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
                    margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(color: isSelected ? kPurple : kCardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: isSelected ? kPurpleLight : kBorderColor)),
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
            const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('NO MATCHES IN THIS CATEGORY', style: TextStyle(color: Colors.white54))))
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
    final bool isJoined = m.joinedUids.contains(appStore.authUid);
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
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: kPurple.withOpacity(0.2), borderRadius: BorderRadius.circular(6), border: Border.all(color: kPurpleLight.withOpacity(0.5))), child: Text(m.id, style: const TextStyle(color: kPurpleLight, fontSize: 10, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(m.title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900, height: 1.2))),
                    const SizedBox(width: 6),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorderColor)), child: Text(m.time, style: const TextStyle(color: Colors.white70, fontSize: 9))),
                  ],
                ),
                const SizedBox(height: 8),
                Text(m.mode, style: const TextStyle(color: kPurpleLight, fontSize: 10, fontWeight: FontWeight.w700)),
                if (m.roomId.isNotEmpty || m.status == 'ONGOING') ...[
                  const SizedBox(height: 8),
                  if (m.status == 'ONGOING' && m.roomId.isNotEmpty && (isJoined || appStore.isAdmin))
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8), border: Border.all(color: kGreen.withOpacity(0.5))), child: Text('Room ID: ${m.roomId}  |  Pass: ${m.roomPass}', style: const TextStyle(color: kGreen, fontSize: 11, fontWeight: FontWeight.bold)))
                  else
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorderColor)), child: Text(isJoined ? '🔒 Room ID Locked (Match ONGOING hone par dikhega)' : '🔒 Join to View Room ID', style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold))),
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
                        SizedBox(width: 70, child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: progress, minHeight: 4, backgroundColor: kBorderColor, valueColor: const AlwaysStoppedAnimation<Color>(kPurpleLight)))),
                      ],
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () => showRulesDialog(context, m),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: kBorderColor), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                      child: const Text('VIEW RULES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: (m.joinedSlots >= m.totalSlots || isJoined) ? null : () => showJoinMatchDialog(context, m),
                      style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10)),
                      child: Text(isJoined ? 'JOINED' : (m.joinedSlots >= m.totalSlots ? 'FULL' : 'JOIN'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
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
            child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, color: kPurpleLight, size: 8), SizedBox(width: 6), Text('ELITE RANKINGS', style: TextStyle(color: kPurpleLight, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2))]),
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
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(isWeekly ? Icons.star : Icons.star_border, color: isWeekly ? Colors.white : Colors.white54, size: 16), const SizedBox(width: 6), Text('WEEKLY', style: TextStyle(color: isWeekly ? Colors.white : Colors.white54, fontWeight: FontWeight.w800, fontSize: 12))]),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isWeekly = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: !isWeekly ? kPurple : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(!isWeekly ? Icons.star : Icons.star_border, color: !isWeekly ? Colors.white : Colors.white54, size: 16), const SizedBox(width: 6), Text('MONTHLY', style: TextStyle(color: !isWeekly ? Colors.white : Colors.white54, fontWeight: FontWeight.w800, fontSize: 12))]),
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
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              itemCount: players.length, separatorBuilder: (_, __) => const SizedBox(height: 10),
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
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: rank <= 3 ? rankColor.withOpacity(0.5) : kBorderColor, width: rank <= 3 ? 1.5 : 1)),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: rankColor.withOpacity(0.15), shape: BoxShape.circle, border: Border.all(color: rankColor, width: 1.5)),
            alignment: Alignment.center,
            child: rank <= 3 ? Icon(Icons.workspace_premium, color: rankColor, size: 20) : Text('#$rank', style: TextStyle(color: rankColor, fontWeight: FontWeight.w900, fontSize: 13)),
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

// ==================== WALLET SCREEN ====================
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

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
            Text('Available: ₹${appStore.totalBalance.toStringAsFixed(0)}\nMin ₹${appStore.minWithdraw.toStringAsFixed(0)} • Max ₹${appStore.maxWithdraw.toStringAsFixed(0)}', style: const TextStyle(color: kPurpleLight, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(controller: amountCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Amount (₹)', labelStyle: TextStyle(color: Colors.white70))),
            const SizedBox(height: 8),
            TextField(controller: upiCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Your UPI ID (name@upi)', labelStyle: TextStyle(color: Colors.white70))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text) ?? 0;
              final err = await appStore.submitWithdrawRequest(amt, upiCtrl.text);
              if (!context.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? 'Withdraw Request Submitted!'), backgroundColor: err != null ? kRed : kGreen));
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
            width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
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
            width: double.infinity, height: 54,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCashScreen())),
              icon: const Icon(Icons.add, color: Colors.black, size: 20),
              label: const Text('ADD CASH (UPI / QR)', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity, height: 54,
            child: ElevatedButton(
              onPressed: () => _showWithdrawDialog(context),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16161C), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: kBorderColor))),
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
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('NO TRANSACTIONS FOUND', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.w700, fontStyle: FontStyle.italic))))
          else
            ...appStore.transactions.take(5).map((tx) => _buildTxTile(tx)),
        ],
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Amount ₹${appStore.minDeposit.toStringAsFixed(0)} se ₹${appStore.maxDeposit.toStringAsFixed(0)} ke beech hona chahiye'), backgroundColor: kRed));
      return;
    }
    final upiUrl = 'upi://pay?pa=${Uri.encodeComponent(appStore.adminUpiId)}&pn=Rank%20Rush&am=${amt.toStringAsFixed(2)}&cu=INR';
    try {
      final ok = await launchUrl(Uri.parse(upiUrl), mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI App nahi mila! QR scan karein ya UPI ID copy karein.'), backgroundColor: kRed));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI App open nahi hua! QR scan karein ya UPI ID copy karein.'), backgroundColor: kRed));
      }
    }
  }

  Future<void> _submitRequest() async {
    final amt = double.tryParse(amountCtrl.text) ?? selectedAmount;
    final err = await appStore.submitDepositRequest(amt, utrCtrl.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deposit Request Submitted! Admin UTR verify karke coins add karega.'), backgroundColor: kGreen));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err), backgroundColor: kRed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final amt = double.tryParse(amountCtrl.text) ?? selectedAmount;
    final qrUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=${Uri.encodeComponent("upi://pay?pa=${appStore.adminUpiId}&pn=RankRush&am=${amt.toStringAsFixed(0)}&cu=INR")}';

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text('ADD CASH', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    spacing: 8, runSpacing: 8,
                    children: [10, 20, 50, 100, 200, 500, 1000].map((v) {
                      final sel = selectedAmount == v.toDouble();
                      return GestureDetector(
                        onTap: () => setState(() { selectedAmount = v.toDouble(); amountCtrl.text = v.toString(); }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(color: sel ? kPurple : kBgColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: sel ? kPurpleLight : kBorderColor)),
                          child: Text('₹$v', style: TextStyle(color: sel ? Colors.white : Colors.white70, fontWeight: FontWeight.bold)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl, keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    onChanged: (v) { final d = double.tryParse(v); if (d != null) setState(() => selectedAmount = d); },
                    decoration: const InputDecoration(
                      labelText: 'Enter Custom Amount (₹)', labelStyle: TextStyle(color: Colors.white70),
                      prefixText: '₹ ', prefixStyle: TextStyle(color: kGreen, fontSize: 18, fontWeight: FontWeight.bold),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('2. PAYMENT (UPI APP / QR / UPI ID)', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity, height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _openUpiApp,
                      icon: const Icon(Icons.open_in_new, color: Colors.black),
                      label: Text('PAY ₹${amt.toStringAsFixed(0)} VIA UPI APP', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 14)),
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Center(child: Text('PhonePe / GPay / Paytm installed ho toh seedha khul jayega', style: TextStyle(color: Colors.white54, fontSize: 10))),
                  const SizedBox(height: 16),
                  const Divider(color: kBorderColor),
                  const SizedBox(height: 12),
                  const Text('OR SCAN QR / COPY UPI ID', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Image.network(qrUrl, height: 190, width: 190, errorBuilder: (_, __, ___) => Container(height: 190, width: 190, alignment: Alignment.center, color: Colors.white, child: const Text('QR Load Failed\nUse UPI ID below', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 11)))),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(child: Text('Scan to pay ₹${amt.toStringAsFixed(0)}', style: const TextStyle(color: kGreen, fontSize: 12, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorderColor)),
                    child: Row(
                      children: [
                        const Text('Admin UPI ID: ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Expanded(child: Text(appStore.adminUpiId, style: const TextStyle(color: kPurpleLight, fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis)),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: appStore.adminUpiId));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI ID Copied!')));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: kPurple, borderRadius: BorderRadius.circular(8)),
                            child: const Row(children: [Icon(Icons.copy, color: Colors.white, size: 14), SizedBox(width: 4), Text('COPY', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                      labelText: 'UTR / Transaction ID', labelStyle: TextStyle(color: Colors.white70),
                      hintText: 'e.g. 123456789012', hintStyle: TextStyle(color: Colors.white30),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity, height: 54,
                    child: ElevatedButton(
                      onPressed: _submitRequest,
                      style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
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

Widget _buildTxTile(WalletTransaction tx) {
  Color c = kGreen;
  IconData icon = Icons.arrow_downward;
  if (tx.type == 'WITHDRAW' || tx.type == 'MATCH_ENTRY') { c = kRed; icon = Icons.arrow_upward; }
  else if (tx.type == 'MATCH_REFUND') { c = kGreen; icon = Icons.undo; }
  else if (tx.type == 'DEPOSIT') { c = kBlue; icon = Icons.add; }
  else if (tx.type == 'PRIZE') { c = Colors.amber; icon = Icons.emoji_events; }
  final isPending = tx.status == 'PENDING', isRejected = tx.status == 'REJECTED';
  final statusColor = isRejected ? kRed : isPending ? Colors.orange : kGreen;
  return Container(
    margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
  void initState() {
    super.initState();
    appStore.addListener(_onStore);
  }
  void _onStore() { if (mounted) setState(() {}); }
  @override
  void dispose() {
    appStore.removeListener(_onStore);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final list = appStore.transactions.where((tx) {
      if (filter == 'ALL') return true;
      if (filter == 'MATCH') return tx.type == 'MATCH_ENTRY' || tx.type == 'MATCH_REFUND';
      if (filter == 'PRIZE') return tx.type == 'PRIZE';
      return tx.type == filter;
    }).toList();
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(backgroundColor: kCardColor, title: const Text('STATEMENT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), iconTheme: const IconThemeData(color: kPurpleLight)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.all(12),
            child: Row(
              children: ['ALL', 'DEPOSIT', 'WITHDRAW', 'MATCH', 'PRIZE'].map((f) {
                final sel = filter == f;
                return GestureDetector(
                  onTap: () => setState(() => filter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                : ListView.builder(padding: const EdgeInsets.all(12), itemCount: list.length, itemBuilder: (_, i) => _buildTxTile(list[i])),
          ),
        ],
      ),
    );
  }
}

// ==================== PROFILE SCREEN ====================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _secretTapCount = 0;

  void _onSecretFooterTap() {
    if (!appStore.isAdmin) {
      _secretTapCount = 0;
      return;
    }
    _secretTapCount++;
    if (_secretTapCount >= 5) { _secretTapCount = 0; _askAdminPin(); }
    else if (_secretTapCount >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(duration: const Duration(milliseconds: 600), content: Text('Tap ${5 - _secretTapCount} more time(s)...')));
    }
  }

  void _askAdminPin() {
    if (!appStore.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Access Denied: Admin Only!'), backgroundColor: kRed),
      );
      return;
    }
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('ADMIN VERIFICATION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        content: TextField(controller: pinCtrl, obscureText: true, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Enter Secret Admin PIN', labelStyle: TextStyle(color: Colors.white70))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () {
              if (pinCtrl.text.trim() == appStore.adminPin) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('SECURITY & ACCOUNT', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              GestureDetector(
                onTap: () async {
                  await appStore.logout();
                  if (!context.mounted) return;
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                },
                child: const Text('LOGOUT', style: TextStyle(color: kRed, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92, height: 92,
                decoration: BoxDecoration(
                  color: const Color(0xFF14141A), shape: BoxShape.circle, border: Border.all(color: kPurpleLight, width: 2.5),
                  boxShadow: [BoxShadow(color: kPurple.withOpacity(0.45), blurRadius: 18, spreadRadius: 2)],
                ),
                child: const Icon(Icons.person_outline, color: kPurpleLight, size: 44),
              ),
              Positioned(
                bottom: 2, right: 2,
                child: Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(color: kGreen, shape: BoxShape.circle, border: Border.all(color: kBgColor, width: 2)),
                  child: const Icon(Icons.verified, color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(appStore.currentIgn, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
          const SizedBox(height: 4),
          Text(
            'Phone: ${appStore.currentPhone} • UID: ${appStore.currentUid}',
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(child: _statCard('${appStore.playedCount}', 'PLAYED', Colors.white)),
              const SizedBox(width: 10),
              Expanded(child: _statCard('₹${appStore.winnings.toStringAsFixed(0)}', 'WON', kGreen)),
              const SizedBox(width: 10),
              Expanded(child: _statCard('${appStore.userKills}', 'KILLS', kPurpleLight)),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMatchesScreen())),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: kCardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kPurpleLight.withOpacity(0.6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: kPurple.withOpacity(0.25), borderRadius: BorderRadius.circular(10), border: Border.all(color: kPurpleLight)),
                    child: const Icon(Icons.sports_esports, color: kPurpleLight, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MY MATCHES', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                        const SizedBox(height: 3),
                        Text('${appStore.myMatches.length} Joined • ${appStore.pendingMyMatchesCount} Upcoming/Ongoing', style: const TextStyle(color: kPurpleLight, fontSize: 10, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  if (appStore.pendingMyMatchesCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(10)),
                      child: Text('${appStore.pendingMyMatchesCount}', style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w900)),
                    ),
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right, color: kPurpleLight, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.person_outline,
            title: 'PERSONAL INFO',
            subtitle: 'EDIT PROFILE',
            onTap: () => _showEditProfileDialog(context),
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.bar_chart,
            title: 'GAME STATISTICS',
            subtitle: 'LIFETIME DATA',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameStatsScreen())),
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.share_outlined,
            title: 'REFER & EARN',
            subtitle: 'SHARE REFERRAL CODE',
            onTap: () => _showReferDialog(context),
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.help_outline,
            title: 'SUPPORT',
            subtitle: '24/7 LIVE HELP',
            onTap: () => showSupportDialog(context),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: _onSecretFooterTap, behavior: HitTestBehavior.opaque,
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

  void _showChangePasswordDialog(BuildContext context) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('CHANGE PASSWORD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: oldCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Purana Password', labelStyle: TextStyle(color: Colors.white70))),
            const SizedBox(height: 8),
            TextField(controller: newCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Naya Password (min 6 chars)', labelStyle: TextStyle(color: Colors.white70))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () async {
              final err = await appStore.changePassword(oldCtrl.text, newCtrl.text);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? 'Password Changed Successfully!'), backgroundColor: err == null ? kGreen : kRed));
            },
            child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final nCtrl = TextEditingController(text: appStore.currentIgn == 'PLAYER' ? '' : appStore.currentIgn);
    final pCtrl = TextEditingController(text: appStore.currentPhone);
    final uCtrl = TextEditingController(text: appStore.currentUid);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('EDIT PROFILE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Player Name', labelStyle: TextStyle(color: Colors.white70))),
            const SizedBox(height: 8),
            TextField(
              controller: pCtrl,
              readOnly: true,
              style: const TextStyle(color: Colors.white54),
              decoration: const InputDecoration(
                labelText: 'Phone Number (Locked)',
                labelStyle: TextStyle(color: Colors.white70),
                helperText: 'Phone number login ke waqt fix hota hai',
                helperStyle: TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ),
            const SizedBox(height: 8),
            TextField(controller: uCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Free Fire UID', labelStyle: TextStyle(color: Colors.white70))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () async {
              if (nCtrl.text.trim().isEmpty || pCtrl.text.trim().isEmpty || uCtrl.text.trim().isEmpty) return;
              await appStore.updateProfileInfo(name: nCtrl.text, phone: pCtrl.text, ffUid: uCtrl.text);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Updated!'), backgroundColor: kGreen));
            },
            child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showReferDialog(BuildContext context) {
    final code = appStore.myReferralCode;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('REFER & EARN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Apne dosto ko ye code share karein:', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: kPurpleLight)),
              child: Text(code, style: const TextStyle(color: kPurpleLight, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: 'Join Rank Rush Free Fire Tournaments! Use my Referral Code: $code'));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Referral text copied!'), backgroundColor: kGreen));
                },
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('COPY & SHARE'),
                style: ElevatedButton.styleFrom(backgroundColor: kPurple, foregroundColor: Colors.white),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(color: Colors.white54))),
        ],
      ),
    );
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: const Text('SUPPORT 24/7', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.chat, color: kGreen),
              title: const Text('WhatsApp Support', style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Text(appStore.supportWhatsapp, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              onTap: () async {
                final url = 'https://wa.me/${appStore.supportWhatsapp.replaceAll(RegExp(r'[^0-9]'), '')}';
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.send, color: kBlue),
              title: const Text('Telegram Channel', style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Text(appStore.supportTelegram, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              onTap: () async {
                if (appStore.supportTelegram.isNotEmpty && await canLaunchUrl(Uri.parse(appStore.supportTelegram))) {
                  await launchUrl(Uri.parse(appStore.supportTelegram), mode: LaunchMode.externalApplication);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.email, color: Colors.amber),
              title: const Text('Email Support', style: TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Text(appStore.supportEmail, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              onTap: () async {
                final url = 'mailto:${appStore.supportEmail}';
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url));
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CLOSE', style: TextStyle(color: Colors.white54))),
        ],
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      child: Row(
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF18181F), borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorderColor)), child: Icon(icon, color: Colors.white70, size: 20)),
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
      ),
    );
  }
}

class GameStatsScreen extends StatelessWidget {
  const GameStatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: kBgColor,
          appBar: AppBar(backgroundColor: kCardColor, title: const Text('GAME STATISTICS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), iconTheme: const IconThemeData(color: kPurpleLight)),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _statTile('Total Matches Played', '${appStore.playedCount}', Colors.white),
                const SizedBox(height: 12),
                _statTile('Total Kills', '${appStore.userKills}', kPurpleLight),
                const SizedBox(height: 12),
                _statTile('Total Winnings', '₹${appStore.winnings.toStringAsFixed(0)}', kGreen),
                const SizedBox(height: 12),
                _statTile('Total Deposit', '₹${appStore.deposit.toStringAsFixed(0)}', kBlue),
                const SizedBox(height: 12),
                _statTile('Total Balance', '₹${appStore.totalBalance.toStringAsFixed(0)}', Colors.amber),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statTile(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}


class MyMatchesScreen extends StatelessWidget {
  const MyMatchesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appStore,
      builder: (context, _) {
        final list = appStore.myMatches;
        return Scaffold(
          backgroundColor: kBgColor,
          appBar: AppBar(backgroundColor: kCardColor, title: Text('MY MATCHES (${list.length})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), iconTheme: const IconThemeData(color: kPurpleLight)),
          body: list.isEmpty
              ? const Center(child: Text('Aapne abhi tak koi match join nahi kiya.', style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final m = list[i];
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
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: m.status == 'UPCOMING' ? kPurple : (m.status == 'ONGOING' ? Colors.orange : kGreen), borderRadius: BorderRadius.circular(6)),
                                child: Text(m.status, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(m.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('Time: ${m.time} | Entry: ₹${m.entryFee.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                          const SizedBox(height: 10),
                          if (m.status == 'ONGOING' && m.roomId.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: kGreen.withOpacity(0.6))),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(child: Text('Room ID: ${m.roomId}  |  Pass: ${m.roomPass}', style: const TextStyle(color: kGreen, fontSize: 12, fontWeight: FontWeight.bold))),
                                  GestureDetector(
                                    onTap: () {
                                      Clipboard.setData(ClipboardData(text: 'Room ID: ${m.roomId} Pass: ${m.roomPass}'));
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room Details Copied!')));
                                    },
                                    child: const Icon(Icons.copy, color: kGreen, size: 16),
                                  ),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: kBgColor, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorderColor)),
                              child: Text(
                                m.status == 'ONGOING' ? 'Room ID abhi set nahi hua hai.' : '🔒 Room ID Locked (Match ONGOING hone par yahan dikhega).',
                                style: const TextStyle(color: Colors.white54, fontSize: 11),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

// ==================== ADMIN PANEL (SECTION-WISE TABS) ====================
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  final pinCtrl = TextEditingController(text: appStore.adminPin);
  final waCtrl = TextEditingController(text: appStore.supportWhatsapp);
  final tgCtrl = TextEditingController(text: appStore.supportTelegram);
  final emailCtrl = TextEditingController(text: appStore.supportEmail);

  late TabController _tabController;

  // Match Create Controllers
  final titleCtrl = TextEditingController();
  final timeCtrl = TextEditingController(text: '08:00 PM | 05 SEP');
  final prizeCtrl = TextEditingController(text: '700');
  final killCtrl = TextEditingController(text: '15');
  final entryCtrl = TextEditingController(text: '20');
  final slotsCtrl = TextEditingController(text: '50');
  final imageCtrl = TextEditingController();

  // Settings Controllers
  final noticeCtrl = TextEditingController(text: appStore.noticeText);
  final upiCtrl = TextEditingController(text: appStore.adminUpiId);
  final qrCtrl = TextEditingController(text: appStore.adminQrUrl);
  final minDepCtrl = TextEditingController(text: appStore.minDeposit.toStringAsFixed(0));
  final maxDepCtrl = TextEditingController(text: appStore.maxDeposit.toStringAsFixed(0));
  final minWdCtrl = TextEditingController(text: appStore.minWithdraw.toStringAsFixed(0));
  final maxWdCtrl = TextEditingController(text: appStore.maxWithdraw.toStringAsFixed(0));

  // Filters
  String depFilter = 'PENDING';
  String wdFilter = 'PENDING';
  String userSearch = '';

  String selectedGame = 'FREE FIRE';
  String selectedMode = 'BR SOLO';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    appStore.addListener(_onStore);
  }

  void _onStore() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    appStore.removeListener(_onStore);
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _savePaymentSettings() async {
    await appStore.updatePaymentSettings(
      upi: upiCtrl.text,
      qrUrl: qrCtrl.text,
      minDep: double.tryParse(minDepCtrl.text) ?? 10,
      maxDep: double.tryParse(maxDepCtrl.text) ?? 10000,
      minWd: double.tryParse(minWdCtrl.text) ?? 10,
      maxWd: double.tryParse(maxWdCtrl.text) ?? 10000,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment Settings Saved!'), backgroundColor: kGreen),
    );
  }

  Future<void> _createMatch() async {
    if (titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Match Title likhein!'), backgroundColor: kRed),
      );
      return;
    }
    await appStore.createMatch(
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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New Match Created Online!'), backgroundColor: kGreen),
    );
  }

  void _confirmCancelMatch(MatchItem m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: Text('Cancel Match ${m.id}?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        content: Text(
          'Is match ko cancel/delete karein? Jitne players (${m.joinedSlots}) joined hain sabki Entry Fee ₹${m.entryFee.toStringAsFixed(0)} automatically unke wallet me refund ho jayegi.',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('NO', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kRed),
            onPressed: () async {
              await appStore.cancelAndRefundMatch(m);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Match Cancelled & Entry Fees Refunded!'), backgroundColor: kGreen));
            },
            child: const Text('YES, CANCEL + REFUND', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showPlayersListDialog(MatchItem m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: Text('Joined Players (${m.joinedSlots}/${m.totalSlots})',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        content: SizedBox(
          width: double.maxFinite,
          child: m.joinedPlayers.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No players joined yet.', style: TextStyle(color: Colors.white54)),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: m.joinedPlayers.length,
                  itemBuilder: (_, i) => ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      backgroundColor: kPurple.withOpacity(0.25),
                      child: Text('${i + 1}', style: const TextStyle(color: kPurpleLight, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(m.joinedPlayers[i], style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPurple),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CLOSE', style: TextStyle(color: Colors.white)),
          ),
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
                TextField(controller: eImage, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Photo / Banner URL (Google Drive Link ya Direct)', labelStyle: TextStyle(color: Colors.white70))),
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
              onPressed: () async {
                if (eTitle.text.trim().isEmpty) return;
                await appStore.updateMatch(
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
                if (!ctx.mounted) return;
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
            onPressed: () async {
              await appStore.updateRoomDetails(m, rId.text.trim(), rPass.text.trim());
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
            },
            child: const Text('SAVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showResultDialog(MatchItem m) {
    if (m.joinedPlayers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Abhi kisi ne is match me join nahi kiya!'), backgroundColor: kRed),
      );
      return;
    }

    String selectedPlayer = m.joinedPlayers.first;
    final perKillCtrl = TextEditingController(text: m.perKill.toStringAsFixed(0));
    final killsCtrl = TextEditingController();
    final prizeCtrl = TextEditingController(text: '0');
    bool weekly = true;

    void recalc() {
      final double pk = double.tryParse(perKillCtrl.text.trim()) ?? m.perKill;
      final int k = int.tryParse(killsCtrl.text.trim()) ?? 0;
      final double total = k * pk;
      prizeCtrl.text = total.toStringAsFixed(0);
    }

    void loadSelected(String p) {
      final old = m.declaredResults[p];
      if (old != null) {
        final k = ((old['kills'] ?? 0) as num).toInt();
        final pk = ((old['perKill'] ?? m.perKill) as num).toDouble();
        killsCtrl.text = k > 0 ? k.toString() : '';
        perKillCtrl.text = pk.toStringAsFixed(0);
      } else {
        killsCtrl.clear();
        perKillCtrl.text = m.perKill.toStringAsFixed(0);
      }
      recalc();
    }

    loadSelected(selectedPlayer);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final bool alreadyDone = m.declaredResults.containsKey(selectedPlayer);
          return AlertDialog(
            backgroundColor: kCardColor,
            title: Text('Declare Result (${m.id})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Joined Player:', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: selectedPlayer,
                    isExpanded: true,
                    dropdownColor: kCardColor,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    decoration: const InputDecoration(
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                    ),
                    items: m.joinedPlayers.map((p) {
                      final done = m.declaredResults.containsKey(p);
                      return DropdownMenuItem<String>(
                        value: p,
                        child: Text(done ? '$p  ✓ Done' : p, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setS(() {
                        selectedPlayer = v;
                        loadSelected(v);
                      });
                    },
                  ),
                  if (alreadyDone) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange)),
                      child: const Text(
                        '⚠️ Ye player pehle se declare hai. Update karne par sirf difference adjust hoga.',
                        style: TextStyle(color: Colors.orange, fontSize: 10.5),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: perKillCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          onChanged: (_) {
                            recalc();
                            setS(() {});
                          },
                          decoration: const InputDecoration(
                            labelText: 'Per Kill ₹',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: killsCtrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          onChanged: (_) {
                            recalc();
                            setS(() {});
                          },
                          decoration: const InputDecoration(
                            labelText: 'Kills',
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: prizeCtrl,
                    readOnly: true,
                    style: const TextStyle(color: kGreen, fontWeight: FontWeight.w900, fontSize: 18),
                    decoration: const InputDecoration(
                      labelText: 'Total Kill Prize (Auto Calculated)',
                      labelStyle: TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: kBgColor,
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kGreen)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text('Weekly Leaderboard? ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Switch(
                        value: weekly,
                        activeColor: kPurpleLight,
                        onChanged: (v) => setS(() => weekly = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kGreen),
                onPressed: () async {
                  final double pk = double.tryParse(perKillCtrl.text.trim()) ?? m.perKill;
                  final int k = int.tryParse(killsCtrl.text.trim()) ?? 0;
                  final double p = k * pk;

                  if (pk != m.perKill) {
                    await appStore.updateMatchPerKill(m, pk);
                  }

                  String ign = selectedPlayer;
                  String ffUid = '';
                  final idx = selectedPlayer.lastIndexOf(' (');
                  if (idx > 0 && selectedPlayer.endsWith(')')) {
                    ign = selectedPlayer.substring(0, idx).trim();
                    ffUid = selectedPlayer.substring(idx + 2, selectedPlayer.length - 1).trim();
                  }

                  await appStore.declareMatchResult(
                    match: m,
                    playerKey: selectedPlayer,
                    playerName: ign,
                    playerFfUid: ffUid,
                    kills: k,
                    prizeMoney: p,
                    isWeekly: weekly,
                  );

                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Saved: $ign ($k Kills × ₹${pk.toStringAsFixed(0)} = ₹${p.toStringAsFixed(0)})'),
                      backgroundColor: kGreen,
                    ),
                  );
                },
                child: Text(alreadyDone ? 'UPDATE RESULT' : 'SAVE RESULT', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showUserHistoryDialog(Map<String, dynamic> user) {
    final uid = user['docId'] as String;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: kCardColor,
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxHeight: 550),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('${user['name']} - History', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16), overflow: TextOverflow.ellipsis)),
                  IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              Text('Phone: ${user['phone']} • FF UID: ${user['ffUid']}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
              const SizedBox(height: 12),
              const Text('RECENT TRANSACTIONS', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 12)),
              const SizedBox(height: 6),
              SizedBox(
                height: 380,
                width: double.maxFinite,
                child: FutureBuilder<QuerySnapshot>(
                  future: appStore._db.collection('transactions').where('authUid', isEqualTo: uid).get(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snap.hasData || snap.data!.docs.isEmpty) return const Center(child: Text('No transactions found.', style: TextStyle(color: Colors.white54)));
                    final list = snap.data!.docs.map((d) => WalletTransaction.fromDoc(d)).toList();
                    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
                    return ListView.builder(shrinkWrap: true, itemCount: list.length, itemBuilder: (_, i) => _buildTxTile(list[i]));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUserAdjustDialog(Map<String, dynamic> user) {
    final depCtrl = TextEditingController(text: '0');
    final winCtrl = TextEditingController(text: '0');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kCardColor,
        title: Text('Adjust Wallet: ${user['name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Phone: ${user['phone']} | FF UID: ${user['ffUid']}\nCurrent: Dep ₹${(user['deposit'] ?? 0).toStringAsFixed(0)} | Win ₹${(user['winnings'] ?? 0).toStringAsFixed(0)}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
            const SizedBox(height: 10),
            TextField(controller: depCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Deposit +/- (₹)', labelStyle: TextStyle(color: Colors.white70))),
            const SizedBox(height: 8),
            TextField(controller: winCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Winnings +/- (₹)', labelStyle: TextStyle(color: Colors.white70))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kBlue),
            onPressed: () async {
              await appStore.adjustWalletForUser(
                user['docId'],
                addDeposit: double.tryParse(depCtrl.text) ?? 0,
                addWinnings: double.tryParse(winCtrl.text) ?? 0,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wallet Adjusted!'), backgroundColor: kGreen));
            },
            child: const Text('APPLY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!appStore.isAdmin) {
      return Scaffold(
        backgroundColor: kBgColor,
        appBar: AppBar(
          backgroundColor: kCardColor,
          title: const Text('ACCESS DENIED', style: TextStyle(color: kRed, fontWeight: FontWeight.w900, fontSize: 16)),
        ),
        body: const Center(
          child: Text(
            'Sirf Admin account hi ye panel khol sakta hai.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
      );
    }
    final pendingDeposits = appStore.depositRequests.where((e) => e.status == 'PENDING').length;
    final pendingWithdraws = appStore.withdrawRequests.where((e) => e.status == 'PENDING').length;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kCardColor,
        title: const Text('ADMIN PANEL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        iconTheme: const IconThemeData(color: kPurpleLight),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: kPurpleLight,
          labelColor: kPurpleLight,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
          tabs: [
            const Tab(icon: Icon(Icons.sports_esports, size: 18), text: 'MATCHES'),
            Tab(icon: const Icon(Icons.call_made, size: 18), text: 'WITHDRAW ($pendingWithdraws)'),
            Tab(icon: const Icon(Icons.call_received, size: 18), text: 'DEPOSIT ($pendingDeposits)'),
            Tab(icon: const Icon(Icons.people, size: 18), text: 'USERS (${appStore.allUsers.length})'),
            const Tab(icon: Icon(Icons.settings, size: 18), text: 'SETTINGS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMatchesTab(),
          _buildWithdrawTab(),
          _buildDepositTab(),
          _buildUsersTab(),
          _buildSettingsTab(),
        ],
      ),
    );
  }

  // ==================== TAB 1: MATCHES ====================
  Widget _buildMatchesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kPurpleLight)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CREATE NEW MATCH', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 13)),
                const SizedBox(height: 12),
                _adminField(titleCtrl, 'Match Title'),
                const SizedBox(height: 8),
                _adminField(imageCtrl, 'Photo / Banner URL (Google Drive Link ya Direct Image Link)'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedGame,
                        dropdownColor: kCardColor,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: const InputDecoration(labelText: 'Game', labelStyle: TextStyle(color: Colors.white70)),
                        items: ['FREE FIRE', 'BGMI', 'COD MOBILE'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                        onChanged: (v) => setState(() => selectedGame = v!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedMode,
                        dropdownColor: kCardColor,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: const InputDecoration(labelText: 'Mode', labelStyle: TextStyle(color: Colors.white70)),
                        items: ['BR SOLO', 'BR DUO', 'BR SQUAD'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                        onChanged: (v) => setState(() => selectedMode = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _adminField(timeCtrl, 'Date & Time (e.g. 08:00 PM | 05 SEP)'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _adminField(prizeCtrl, 'Prize ₹')),
                    const SizedBox(width: 6),
                    Expanded(child: _adminField(killCtrl, 'Per Kill ₹')),
                    const SizedBox(width: 6),
                    Expanded(child: _adminField(entryCtrl, 'Entry ₹')),
                  ],
                ),
                const SizedBox(height: 8),
                _adminField(slotsCtrl, 'Max Slots (50)'),
                const SizedBox(height: 12),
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
          Text('MANAGE MATCHES (${appStore.matches.length})', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
          const SizedBox(height: 10),
          if (appStore.matches.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No matches created yet.', style: TextStyle(color: Colors.white54, fontSize: 12))))
          else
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
                    const SizedBox(height: 4),
                    Text('Slots: ${m.joinedSlots}/${m.totalSlots} | Entry: ₹${m.entryFee.toStringAsFixed(0)} | Per Kill: ₹${m.perKill.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    if (m.roomId.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Room: ${m.roomId} / Pass: ${m.roomPass}', style: const TextStyle(color: kGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showEditMatchDialog(m),
                            icon: const Icon(Icons.edit, size: 14),
                            label: const Text('EDIT', style: TextStyle(fontSize: 10)),
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.amber, side: const BorderSide(color: Colors.amber), padding: const EdgeInsets.symmetric(horizontal: 4)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showRoomDialog(m),
                            icon: const Icon(Icons.key, size: 14),
                            label: const Text('ROOM', style: TextStyle(fontSize: 10)),
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: kBorderColor), padding: const EdgeInsets.symmetric(horizontal: 4)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showResultDialog(m),
                            icon: const Icon(Icons.emoji_events, size: 14),
                            label: const Text('RESULT', style: TextStyle(fontSize: 10)),
                            style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 4)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _showPlayersListDialog(m),
                            icon: const Icon(Icons.group, size: 15),
                            label: Text('PLAYERS (${m.joinedPlayers.length}/${m.totalSlots})', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(foregroundColor: kPurpleLight, side: BorderSide(color: kPurpleLight.withOpacity(0.6)), padding: const EdgeInsets.symmetric(horizontal: 4)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmCancelMatch(m),
                            icon: const Icon(Icons.delete_outline, size: 15),
                            label: const Text('CANCEL + REFUND', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(foregroundColor: kRed, side: const BorderSide(color: kRed), padding: const EdgeInsets.symmetric(horizontal: 4)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ==================== TAB 2: WITHDRAW ====================
  Widget _buildWithdrawTab() {
    final list = appStore.withdrawRequests.where((r) {
      if (wdFilter == 'ALL') return true;
      return r.status == wdFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('WITHDRAW REQUESTS', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('User ke UPI ID par payment karke MARK PAID karein. Galat ho toh REJECT + REFUND.', style: TextStyle(color: Colors.white60, fontSize: 11)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['PENDING', 'PAID', 'REJECTED', 'ALL'].map((f) {
                final sel = wdFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => wdFilter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? Colors.orange : kCardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? Colors.orange : kBorderColor),
                    ),
                    child: Text(f, style: TextStyle(color: sel ? Colors.black : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No withdraw requests in this filter.', style: TextStyle(color: Colors.white54))))
          else
            ...list.map((req) {
              final isPending = req.status == 'PENDING';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${req.userIgn} (${req.userUid})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('₹${req.amount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w900, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: Text('UPI: ${req.upiId}', style: const TextStyle(color: kPurpleLight, fontSize: 12, fontWeight: FontWeight.bold))),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: req.upiId));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('UPI ID Copied!')));
                          },
                          child: const Icon(Icons.copy, color: kPurpleLight, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(req.date, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                        Text(req.status, style: TextStyle(color: isPending ? Colors.orange : (req.status == 'PAID' ? kGreen : kRed), fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (isPending) ...[
                      const SizedBox(height: 10),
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
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ==================== TAB 3: DEPOSIT ====================
  Widget _buildDepositTab() {
    final list = appStore.depositRequests.where((r) {
      if (depFilter == 'ALL') return true;
      return r.status == depFilter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('DEPOSIT / ADD CASH REQUESTS', style: TextStyle(color: kBlue, fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('UPI me payment verify karke UTR match karein, phir APPROVE (+COINS) dabayein.', style: TextStyle(color: Colors.white60, fontSize: 11)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['PENDING', 'APPROVED', 'REJECTED', 'ALL'].map((f) {
                final sel = depFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => depFilter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? kBlue : kCardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? kBlue : kBorderColor),
                    ),
                    child: Text(f, style: TextStyle(color: sel ? Colors.white : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No deposit requests in this filter.', style: TextStyle(color: Colors.white54))))
          else
            ...list.map((req) {
              final isPending = req.status == 'PENDING';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${req.userIgn} (${req.userUid})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('₹${req.amount.toStringAsFixed(0)}', style: const TextStyle(color: kGreen, fontWeight: FontWeight.w900, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('UTR: ${req.utr}', style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(req.date, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                        Text(req.status, style: TextStyle(color: isPending ? Colors.orange : (req.status == 'APPROVED' ? kGreen : kRed), fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (isPending) ...[
                      const SizedBox(height: 10),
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
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ==================== TAB 4: USERS ====================
  Widget _buildUsersTab() {
    final q = userSearch.trim().toLowerCase();
    final list = appStore.allUsers.where((u) {
      if (q.isEmpty) return true;
      final name = (u['name'] ?? '').toString().toLowerCase();
      final phone = (u['phone'] ?? '').toString().toLowerCase();
      final uid = (u['ffUid'] ?? '').toString().toLowerCase();
      return name.contains(q) || phone.contains(q) || uid.contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ALL USERS DATA', style: TextStyle(color: kPurpleLight, fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('Har registered player ka Naam, Phone, FF UID, Wallet aur Stats.', style: TextStyle(color: Colors.white60, fontSize: 11)),
          const SizedBox(height: 12),
          TextField(
            style: const TextStyle(color: Colors.white),
            onChanged: (v) => setState(() => userSearch = v),
            decoration: const InputDecoration(
              hintText: 'Search by Name / Phone / FF UID',
              hintStyle: TextStyle(color: Colors.white38),
              prefixIcon: Icon(Icons.search, color: kPurpleLight),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: kBorderColor)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: kPurpleLight)),
            ),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Koi user nahi mila.', style: TextStyle(color: Colors.white54))))
          else
            ...list.map((u) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorderColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${u['name'] ?? 'PLAYER'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                        Text('Dep ₹${(u['deposit'] ?? 0).toStringAsFixed(0)} | Win ₹${(u['winnings'] ?? 0).toStringAsFixed(0)}', style: const TextStyle(color: kGreen, fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Phone: ${u['phone'] ?? ''} • FF UID: ${u['ffUid'] ?? ''}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    Text('Played: ${u['playedCount'] ?? 0} • Kills: ${u['userKills'] ?? 0} • Joined: ${u['createdAt'] ?? ''}', style: const TextStyle(color: Colors.white54, fontSize: 10)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _showUserHistoryDialog(u),
                          icon: const Icon(Icons.history, size: 14),
                          label: const Text('HISTORY', style: TextStyle(fontSize: 10)),
                          style: OutlinedButton.styleFrom(foregroundColor: kPurpleLight, side: const BorderSide(color: kPurpleLight), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _showUserAdjustDialog(u),
                          icon: const Icon(Icons.tune, size: 14),
                          label: const Text('ADJUST WALLET', style: TextStyle(fontSize: 10)),
                          style: OutlinedButton.styleFrom(foregroundColor: kBlue, side: const BorderSide(color: kBlue), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ==================== TAB 5: SETTINGS ====================
  Widget _buildSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                Row(children: [
                  Expanded(child: _adminField(minDepCtrl, 'Min Dep ₹')),
                  const SizedBox(width: 8),
                  Expanded(child: _adminField(maxDepCtrl, 'Max Dep ₹')),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: _adminField(minWdCtrl, 'Min Wd ₹')),
                  const SizedBox(width: 8),
                  Expanded(child: _adminField(maxWdCtrl, 'Max Wd ₹')),
                ]),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _savePaymentSettings,
                    style: ElevatedButton.styleFrom(backgroundColor: kGreen, foregroundColor: Colors.black),
                    child: const Text('SAVE PAYMENT SETTINGS', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      await appStore.updateNotice(noticeCtrl.text);
                      if (!context.mounted) return;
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
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.amber.withOpacity(0.6))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ADMIN SECURITY & SUPPORT', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 13)),
                const SizedBox(height: 10),
                _adminField(pinCtrl, 'Admin Secret PIN (default 1234)'),
                const SizedBox(height: 8),
                _adminField(waCtrl, 'Support WhatsApp Number (e.g. 91XXXXXXXXXX)'),
                const SizedBox(height: 8),
                _adminField(tgCtrl, 'Support Telegram Link'),
                const SizedBox(height: 8),
                _adminField(emailCtrl, 'Support Email'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      await appStore.updateAdminSettings(
                        pin: pinCtrl.text,
                        whatsapp: waCtrl.text,
                        telegram: tgCtrl.text,
                        email: emailCtrl.text,
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin PIN & Support Settings Saved!'), backgroundColor: kGreen));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                    child: const Text('SAVE SECURITY & SUPPORT', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorderColor)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SUMMARY', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 13)),
                SizedBox(height: 8),
                Text('• Matches: Total / Edit / Room ID / Result / Joined Players', style: TextStyle(color: Colors.white60, fontSize: 11)),
                SizedBox(height: 4),
                Text('• Withdraw & Deposit: Filter Pending / Paid / Rejected', style: TextStyle(color: Colors.white60, fontSize: 11)),
                SizedBox(height: 4),
                Text('• Users: Search + Manual Wallet Adjust', style: TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
          ),
        ],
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
