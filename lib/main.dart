import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const TrainTrackerApp());
}

class TrainTrackerApp extends StatelessWidget {
  const TrainTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Indian Train Tracker',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const TrainStatusScreen(),
    );
  }
}

class TrainStatusScreen extends StatefulWidget {
  const TrainStatusScreen({super.key});

  @override
  State<TrainStatusScreen> createState() => _TrainStatusScreenState();
}

class _TrainStatusScreenState extends State<TrainStatusScreen> {
  final TextEditingController trainController = TextEditingController();
  Map<String, dynamic>? trainData;
  bool loading = false;

  void fetchTrainStatus() async {
    if (trainController.text.isEmpty) return;

    setState(() {
      loading = true;
    });

    // Fake delay (API jaisa feel)
    await Future.delayed(const Duration(seconds: 1));

    // Mock data (guaranteed working)
    setState(() {
      trainData = {
        "train_name": "Chennai Mail",
        "current_station_name": "Bhopal Junction",
        "status": "Running",
        "delay": 12,
        "latitude": 23.2599,
        "longitude": 77.4126,
      };
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Indian Train Tracker 🚆"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: trainController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Enter Train Number",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchTrainStatus,
              child: const Text("Track Train"),
            ),
            const SizedBox(height: 20),
            if (loading) const CircularProgressIndicator(),
            if (trainData != null) Expanded(child: trainInfo()),
          ],
        ),
      ),
    );
  }

  Widget trainInfo() {
    final double lat = (trainData!['latitude'] ?? 28.6139).toDouble();
    final double lng = (trainData!['longitude'] ?? 77.2090).toDouble();

    return ListView(
      children: [
        infoTile("Train Name", trainData!['train_name']),
        infoTile("Current Station", trainData!['current_station_name']),
        infoTile("Status", trainData!['status']),
        infoTile("Delay", "${trainData!['delay']} mins"),
        const SizedBox(height: 15),
        SizedBox(
          height: 250,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(lat, lng),
              initialZoom: 6,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.train_tracker',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(lat, lng),
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.train,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget infoTile(String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
