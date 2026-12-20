import 'package:flutter/material.dart';

const Color kBg = Color(0xFF070709);
const Color kCard = Color(0xFF121216);
const Color kBorder = Color(0xFF22222A);
const Color kPurple = Color(0xFF9333EA);
const Color kPurpleLight = Color(0xFFA855F7);
const Color kGreen = Color(0xFF10B981);
const Color kRed = Color(0xFFEF4444);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Sub-Header: SECURITY & ACCOUNT | LOGOUT
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'SECURITY & ACCOUNT',
                style: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'LOGOUT',
                style: TextStyle(
                  color: kRed,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Avatar with Purple Glow & Verified Badge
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
                  boxShadow: [
                    BoxShadow(
                      color: kPurple.withOpacity(0.45),
                      blurRadius: 18,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: kPurpleLight,
                  size: 44,
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: kGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: kBg, width: 2),
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Username & Email
          const Text(
            'SANJEEB_BANCHHOR',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'SANJEEBBANCHHOR506@GMAIL.COM',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 22),

          // Stats Row: PLAYED / WON / KILLS
          Row(
            children: [
              Expanded(
                child: _statCard('0', 'PLAYED', Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard('₹0', 'WON', kGreen),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard('0', 'KILLS', kPurpleLight),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // NOTE: THEME (DARK MODE) card removed as requested.

          // Settings / Menu Cards
          _menuCard(
            icon: Icons.person_outline,
            title: 'PERSONAL INFO',
            subtitle: 'EDIT PROFILE',
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.bar_chart,
            title: 'GAME STATISTICS',
            subtitle: 'LIFETIME DATA',
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.share_outlined,
            title: 'REFER & EARN',
            subtitle: 'REDEEM BONUS',
          ),
          const SizedBox(height: 10),
          _menuCard(
            icon: Icons.help_outline,
            title: 'SUPPORT',
            subtitle: '24/7 LIVE HELP',
          ),
          const SizedBox(height: 28),

          // Footer
          const Text(
            'PRODUCTION ENVIRONMENT • V2.4.0',
            style: TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.4,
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
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF18181F),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kBorder),
            ),
            child: Icon(icon, color: Colors.white70, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: Color(0xFF6B7280),
            size: 20,
          ),
        ],
      ),
    );
  }
}
