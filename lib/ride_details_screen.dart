import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RideDetailsScreen extends StatelessWidget {
  final String rideId;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  RideDetailsScreen({required this.rideId});

  Future<void> _bookRide(BuildContext context, DocumentSnapshot ride) async {
    try {
      final user = _auth.currentUser;
      
      await _firestore.collection('bookings').add({
        'rideId': rideId,
        'passengerId': user?.uid,
        'passengerEmail': user?.email,
        'driverId': ride['driverId'],
        'from': ride['from'],
        'to': ride['to'],
        'date': ride['date'],
        'time': ride['time'],
        'pricePerSeat': ride['pricePerSeat'],
        'status': 'pending',
        'bookedAt': FieldValue.serverTimestamp(),
      });

      int currentSeats = ride['availableSeats'];
      if (currentSeats > 0) {
        await _firestore.collection('rides').doc(rideId).update({
          'availableSeats': currentSeats - 1,
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ride booked successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error booking ride: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Ride Details',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _firestore.collection('rides').doc(rideId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Ride not found'));
          }

          var ride = snapshot.data!;

          return SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(
                  icon: Icons.location_on,
                  title: 'Route',
                  content: '${ride['from']} → ${ride['to']}',
                ),
                SizedBox(height: 16),
                _buildInfoCard(
                  icon: Icons.calendar_today,
                  title: 'Date',
                  content: ride['date'],
                ),
                SizedBox(height: 16),
                _buildInfoCard(
                  icon: Icons.access_time,
                  title: 'Time',
                  content: ride['time'],
                ),
                SizedBox(height: 16),
                _buildInfoCard(
                  icon: Icons.event_seat,
                  title: 'Available Seats',
                  content: '${ride['availableSeats']} seats',
                ),
                SizedBox(height: 16),
                _buildInfoCard(
                  icon: Icons.attach_money,
                  title: 'Price per Seat',
                  content: '₹${ride['pricePerSeat']}',
                ),
                SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: ride['availableSeats'] > 0
                        ? () => _bookRide(context, ride)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF00B4D8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      ride['availableSeats'] > 0 ? 'Book Ride' : 'Fully Booked',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF00B4D8).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Color(0xFF00B4D8)),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
