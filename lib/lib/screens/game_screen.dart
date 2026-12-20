import 'package:flutter/material.dart';

const Color kBg = Color(0xFF070709);
const Color kCard = Color(0xFF121216);
const Color kBorder = Color(0xFF22222A);
const Color kPurple = Color(0xFF9333EA);
const Color kPurpleLight = Color(0xFFA855F7);
const Color kGreen = Color(0xFF10B981);

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String selectedGame = 'ALL GAMES';
  String selectedStatus = 'UPCOMING';

  final List<String> games = ['ALL GAMES', 'BGMI', 'FREE FIRE', 'COD MOBILE'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'MATCH ARENA',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'COMPETE WITH THE BEST',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: kCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: kBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.emoji_events, color: kPurpleLight, size: 16),
                    SizedBox(width: 6),
                    Text(
                      '50',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Game Filter Pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: games.map((game) {
                final bool isSelected = selectedGame == game;
                return GestureDetector(
                  onTap: () => setState(() => selectedGame = game),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? kPurple : kCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? kPurpleLight : kBorder,
                      ),
                    ),
                    child: Text(
                      game,
                      style: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Status Tabs (UPCOMING / ONGOING / COMPLETED)
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBorder),
            ),
            child: Row(
              children: [
                _statusTab('UPCOMING', '30', kPurple),
                _statusTab('ONGOING', '0', Colors.orange),
                _statusTab('COMPLETED', '20', kGreen),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Match Cards
          _buildMatchCard(
            id: '#340',
            title: 'FREE FIRE 🏆 DOUBLE MONEY 🏆\nTOURNAMENT TOP 1-15 🔥 TOP 1-50K',
            time: '12:00 AM | 02 SEP',
            mode: 'BR SOLO • FREE FIRE BATTLE ROYALE',
            prize: '₹700',
            perKill: '₹15',
            entry: '₹20',
            joined: 0,
            totalSlots: 50,
          ),
          const SizedBox(height: 16),
          _buildMatchCard(
            id: '#339',
            title: 'FREE FIRE SOLO CLASH 🏆\nQUICK MATCH',
            time: '08:00 PM | 02 SEP',
            mode: 'BR SOLO • FREE FIRE BATTLE ROYALE',
            prize: '₹400',
            perKill: '₹10',
            entry: '₹10',
            joined: 12,
            totalSlots: 50,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _statusTab(String label, String count, Color dotColor) {
    final bool isSelected = selectedStatus == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedStatus = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? kPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF9CA3AF),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  count,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchCard({
    required String id,
    required String title,
    required String time,
    required String mode,
    required String prize,
    required String perKill,
    required String entry,
    required int joined,
    required int totalSlots,
  }) {
    final double progress = joined / totalSlots;

    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Area (Stylized Gaming Banner)
          Container(
            height: 150,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF2E1065),
                  Color(0xFF7E22CE),
                  Color(0xFF1E1B4B),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Icon(
                    Icons.local_fire_department,
                    size: 130,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
                const Positioned(
                  top: 12,
                  left: 14,
                  child: Text(
                    'FREE FIRE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Center(
                  child: Icon(
                    Icons.sports_esports,
                    color: Colors.white70,
                    size: 50,
                  ),
                ),
              ],
            ),
          ),

          // Card Info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kPurple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: kPurpleLight.withOpacity(0.5)),
                      ),
                      child: Text(
                        id,
                        style: const TextStyle(
                          color: kPurpleLight,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        mode,
                        style: const TextStyle(
                          color: kPurpleLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: kPurpleLight,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: kBorder, height: 1),
                const SizedBox(height: 12),

                // Stats Row: PRIZE / PER KILL / ENTRY
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statCol('PRIZE', prize, kGreen),
                    _statCol('PER KILL', perKill, Colors.amber),
                    _statCol('ENTRY', entry, kPurpleLight),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: kBorder, height: 1),
                const SizedBox(height: 12),

                // Slots & Join Row
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$joined/$totalSlots',
                          style: const TextStyle(
                            color: kPurpleLight,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 80,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                              backgroundColor: kBorder,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                kPurpleLight,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: kBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'VIEW RULES',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: joined >= totalSlots ? null : () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'JOIN',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                      ),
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
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
