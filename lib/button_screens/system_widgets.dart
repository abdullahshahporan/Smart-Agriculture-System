part of 'home_screen.dart';

extension _SystemWidgets on _HomeScreenState {
  Widget _buildStatusList(bool isManualMode) {
    return StreamBuilder<SystemStatus>(
      stream: _firebaseService.getSystemStatusStream(),
      builder: (context, snapshot) {
        // Show loading while connecting
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
              ),
            ),
          );
        }

        // Get system status from Firebase
        final systemStatus = snapshot.data ?? SystemStatus.defaultValues();

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              _buildStatusItem('Motor', systemStatus.motor, Icons.engineering_rounded, isManualMode),
              _buildDivider(),
              _buildStatusItem('Night Light', systemStatus.nightLight, Icons.nightlight_round, isManualMode),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusItem(String title, int status, IconData icon, bool isManualMode) {
    final isActive = status == 1;

    return InkWell(
      onTap: isManualMode
          ? () async {
        // Toggle: 0 -> 1, 1 -> 0
        final newStatus = isActive ? 0 : 1;
        await _toggleDevice(title, newStatus);
      }
          : null, // Disable tap in Auto mode
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF2E7D32),
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isActive ? 'Currently working' : 'Currently inactive',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF2E7D32).withOpacity(0.1) : Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? const Color(0xFF2E7D32).withOpacity(0.5) : Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? const Color(0xFF2E7D32) : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isActive ? 'ON' : 'OFF',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isActive ? const Color(0xFF2E7D32) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Colors.grey.withOpacity(0.2),
      ),
    );
  }

  Future<void> _toggleDevice(String title, int newStatus) async {
    // Convert title to database key format
    String deviceKey;
    switch (title) {
      case 'Motor':
        deviceKey = 'motor';
        break;

      case 'Night Light':
        deviceKey = 'nightLight';
        break;

      default:
        deviceKey = title.toLowerCase().replaceAll(' ', '');
    }

    // Update Firebase
    final success = await _firebaseService.updateDeviceStatus(deviceKey, newStatus);

    if (success) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                newStatus == 1 ? Icons.check_circle : Icons.cancel,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text('$title turned ${newStatus == 1 ? 'ON' : 'OFF'}'),
            ],
          ),
          backgroundColor: newStatus == 1 ? const Color(0xFF2E7D32) : Colors.grey[700],
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('Failed to update $title'),
            ],
          ),
          backgroundColor: Colors.red[700],
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
