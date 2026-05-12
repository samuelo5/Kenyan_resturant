import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nyama Choma Hub \u{1F969}'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Karibu!',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Full Application Demo Navigations',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              
              // Owner controls
              _buildSectionHeader('Owner Controls'),
              _buildAnimatedCard(
                context,
                title: 'Menu Management',
                subtitle: 'Add/Edit Kenyan Cuisines',
                icon: Icons.restaurant_menu,
                delay: 0,
                onTap: () => context.push('/menu'),
              ),
              const SizedBox(height: 16),
              _buildAnimatedCard(
                context,
                title: 'Table QR Generator',
                subtitle: 'Generate M-Pesa QR Codes',
                icon: Icons.qr_code_scanner,
                delay: 100,
                onTap: () => context.push('/qr'),
              ),
              const SizedBox(height: 32),
              
              // System Demo parts
              _buildSectionHeader('System Demos'),
              _buildAnimatedCard(
                context,
                title: 'Customer Menu View',
                subtitle: 'Simulate scanning a QR at a table',
                icon: Icons.smartphone,
                delay: 200,
                color: Colors.purple.shade700,
                onTap: () => context.push('/customer'),
              ),
              const SizedBox(height: 16),
              _buildAnimatedCard(
                context,
                title: 'Kitchen Display System',
                subtitle: 'Live order incoming tickets',
                icon: Icons.soup_kitchen,
                delay: 300,
                color: Colors.orange.shade800,
                onTap: () => context.push('/kitchen'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
      ),
    );
  }

  Widget _buildAnimatedCard(BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required int delay,
    required VoidCallback onTap,
    Color? color,
  }) {
    final primary = color ?? Theme.of(context).primaryColor;
    
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutBack,
      builder: (context, double val, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - val)),
          child: Opacity(
            opacity: val.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: primary, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
