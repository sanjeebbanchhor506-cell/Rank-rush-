import 'package:flutter/material.dart';

const Color kBg = Color(0xFF070709);
const Color kCard = Color(0xFF121216);
const Color kBorder = Color(0xFF22222A);
const Color kPurple = Color(0xFF9333EA);
const Color kPurpleLight = Color(0xFFA855F7);
const Color kGreen = Color(0xFF10B981);
const Color kGold = Color(0xFFFFD700);
const Color kSilver = Color(0xFFC0C0C0);
const Color kBronze = Color(0xFFCD7F32);

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool isWeekly = true;

  // Sample players sorted by KILLS (Highest kills at top)
  final List<Map<String, dynamic>> weeklyPlayers = [
    {'rank': 1, 'name': 'SHADOW_KILLER', 'kills': 48, 'matches': 6, 'won': '₹1,200'},
    {'rank': 2, 'name': 'FF_RAJ_OP', 'kills': 41, 'matches': 6, 'won': '₹850'},
    {'rank': 3, 'name': 'HEADSHOT_99', 'kills': 36, 'matches': 5, 'won': '₹600'},
    {'rank': 4, 'name': 'PRO_SNIPER', 'kills': 29, 'matches': 5, 'won': '₹400'},
    {'rank': 5, 'name': 'ALPHA_GAMER', 'kills': 24, 'matches': 4, 'won': '₹250'},
    {'rank': 6, 'name': 'RUSH_X', 'kills': 19, 'matches': 4, 'won': '₹150'},
  ];

  final List<Map<String, dynamic>> monthlyPlayers = [
    {'rank': 1, 'name': 'FF_RAJ_OP', 'kills': 172, 'matches': 24, 'won': '₹4,500'},
    {'rank': 2, 'name': 'SHADOW_KILLER', 'kills': 158, 'matches': 22, 'won': '₹3,800'},
    {'rank': 3, 'name': 'ALPHA_GAMER', 'kills': 130, 'matches': 20, 'won': '₹2,900'},
    {'rank': 4, 'name': 'HEADSHOT_99', 'kills': 112, 'matches': 18, 'won': '₹2,100'},
    {'rank': 5, 'name': 'PRO_SNIPER', 'kills': 98, 'matches': 16, 'won': '₹1,500'},
  ];

  @override
  Widget build(BuildContext context) {
    final players = isWeekly ? weeklyPlayers : monthlyPlayers;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Elite Rankings Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: kPurple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kPurple.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.circle, color: kPurpleLight, size: 8),
                SizedBox(width: 6),
                Text(
                  'ELITE RANKINGS',
                  style: TextStyle(
                    color: kPurpleLight,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Main Title
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.5,
              ),
              children: [
                TextSpan(
                  text: 'THE ',
                  style: TextStyle(color: Colors.white),
                ),
                TextSpan(
                  text: 'ARENA ',
                  style: TextStyle(color: kPurpleLight),
                ),
                TextSpan(
                  text: 'KINGS',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'REAL-TIME GLOBAL STANDINGS',
            style: TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // Weekly / Monthly Toggle
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => isWeekly = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isWeekly ? kPurple : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isWeekly ? Icons.star : Icons.star_border,
                            color: isWeekly ? Colors.white : const Color(0xFF9CA3AF),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'WEEKLY',
                            style: TextStyle(
                              color: isWeekly ? Colors.white : const Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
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
                      decoration: BoxDecoration(
                        color: !isWeekly ? kPurple : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            !isWeekly ? Icons.star : Icons.star_border,
                            color: !isWeekly ? Colors.white : const Color(0xFF9CA3AF),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'MONTHLY',
                            style: TextStyle(
                              color: !isWeekly ? Colors.white : const Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Top Killers List
          if (players.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: players.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return _buildPlayerRow(players[index]);
              },
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 60),
        Icon(Icons.emoji_events, size: 70, color: Colors.white.withOpacity(0.15)),
        const SizedBox(height: 14),
        const Text(
          'NO RANKINGS YET',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 16,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'BE THE FIRST TO DOMINATE THE ARENA',
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildPlayerRow(Map<String, dynamic> player) {
    final int rank = player['rank'];
    final Color rankColor = rank == 1
        ? kGold
        : rank == 2
            ? kSilver
            : rank == 3
                ? kBronze
                : kPurpleLight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: rank <= 3 ? rankColor.withOpacity(0.5) : kBorder,
          width: rank <= 3 ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Rank Badge
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: rankColor, width: 1.5),
            ),
            alignment: Alignment.center,
            child: rank <= 3
                ? Icon(Icons.workspace_premium, color: rankColor, size: 20)
                : Text(
                    '#$rank',
                    style: TextStyle(
                      color: rankColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
          ),
          const SizedBox(width: 12),

          // Player Name & Matches
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player['name'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${player['matches']} Matches • Won ${player['won']}',
                  style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          // Kills Count (Highlighted)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${player['kills']}',
                style: const TextStyle(
                  color: kGreen,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const Text(
                'KILLS',
                style: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
