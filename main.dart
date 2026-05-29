import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Location Finder',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff1e3a8a), 
          brightness: Brightness.light,
        ),
      ),
      home: const LocationDisplayPage(),
    );
  }
}

class LocationDisplayPage extends StatefulWidget {
  const LocationDisplayPage({super.key});

  @override
  State<LocationDisplayPage> createState() => _LocationDisplayPageState();
}

class _LocationDisplayPageState extends State<LocationDisplayPage> {
  Position? _position;
  String _statusMessage = 'Tap the button below to get your current location.';
  bool _isLoading = false;

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    setState(() {
      _isLoading = true;
      _statusMessage = 'Checking device location services...';
    });

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _statusMessage = 'Location services are disabled. Please turn on your GPS.';
          _isLoading = false;
        });
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _statusMessage = 'Permission denied. The app needs location access to work.';
            _isLoading = false;
          });
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _statusMessage = 'Location permission is permanently denied. Please enable it in settings.';
          _isLoading = false;
        });
        return;
      } 

      setState(() {
        _statusMessage = 'Fetching current coordinates...';
      });

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high
      );
      
      setState(() {
        _position = position;
        _statusMessage = 'Location updated successfully.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Something went wrong: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff1f5f9), // Light grayish-blue background
      appBar: AppBar(
        title: const Text(
          'Location Finder',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xff1e3a8a), // Professional Navy Blue
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Section: Clean Title & Status Banner
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Device Coordinates',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff0f172a),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Retrieve real-time GPS information from your device.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Status Banner (Simple and Clean)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: _isLoading 
                          ? const Color(0xfffef3c7) // Amber for loading
                          : (_position != null ? const Color(0xffdcfce7) : const Color(0xfff1f5f9)), // Green for success
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isLoading 
                            ? const Color(0xfff59e0b).withValues(alpha: 0.3)
                            : (_position != null ? const Color(0xff10b981).withValues(alpha: 0.3) : const Color(0xffcbd5e1)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isLoading 
                              ? Icons.hourglass_top_rounded 
                              : (_position != null ? Icons.check_circle_rounded : Icons.info_rounded),
                          size: 18,
                          color: _isLoading 
                              ? const Color(0xffd97706) 
                              : (_position != null ? const Color(0xff059669) : const Color(0xff64748b)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _statusMessage,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _isLoading 
                                  ? const Color(0xffd97706) 
                                  : (_position != null ? const Color(0xff059669) : const Color(0xff64748b)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Middle Section: Premium Modern Dashboard Card (Sleek but subtle)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xff1e3a8a), Color(0xff1d4ed8)], // Deep to rich blue gradient
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xff1e3a8a).withValues(alpha: 0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Simple Location Pin Icon with soft background
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // LATITUDE DISPLAY
                    _buildCoordinateRow(
                      label: 'LATITUDE',
                      value: _position != null ? _position!.latitude.toStringAsFixed(6) : 'Not Available',
                      icon: Icons.map_rounded,
                    ),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      child: Divider(color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    
                    // LONGITUDE DISPLAY
                    _buildCoordinateRow(
                      label: 'LONGITUDE',
                      value: _position != null ? _position!.longitude.toStringAsFixed(6) : 'Not Available',
                      icon: Icons.explore_rounded,
                    ),
                  ],
                ),
              ),

              // Bottom Section: Standard Professional Button
              ElevatedButton(
                onPressed: _isLoading ? null : _determinePosition,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0f172a), // Dark slate black for a premium look
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xffcbd5e1),
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.my_location_rounded, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'GET MY LOCATION',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper function for coordinate rows
  Widget _buildCoordinateRow({required String label, required String value, required IconData icon}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}