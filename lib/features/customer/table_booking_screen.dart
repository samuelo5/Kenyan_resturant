import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TableBookingScreen extends HookWidget {
  const TableBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedDate = useState<DateTime?>(null);
    final selectedTime = useState<TimeOfDay?>(null);
    final guestsCount = useState<int>(2);
    final isSubmitting = useState<bool>(false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Table'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Reserve your spot at Nyama Hub',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Experience authentic Kenyan dining.',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Date Selection
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.5)),
              ),
              leading: const Icon(Icons.calendar_month),
              title: Text(selectedDate.value == null 
                  ? 'Select Date' 
                  : '${selectedDate.value!.day}/${selectedDate.value!.month}/${selectedDate.value!.year}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (date != null) selectedDate.value = date;
              },
            ),
            const SizedBox(height: 16),

            // Time Selection
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.5)),
              ),
              leading: const Icon(Icons.access_time),
              title: Text(selectedTime.value == null 
                  ? 'Select Time' 
                  : selectedTime.value!.format(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 18, minute: 0),
                );
                if (time != null) selectedTime.value = time;
              },
            ),
            const SizedBox(height: 24),

            // Guests Count
            Text('Number of Guests', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 32),
                  onPressed: () {
                    if (guestsCount.value > 1) guestsCount.value--;
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    '${guestsCount.value}',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, size: 32, color: Colors.green),
                  onPressed: () {
                    if (guestsCount.value < 20) guestsCount.value++;
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Special Requests
            TextField(
              decoration: InputDecoration(
                labelText: 'Special Requests (Optional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 48),

            // Submit Button
            isSubmitting.value 
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                    onPressed: () async {
                      if (selectedDate.value == null || selectedTime.value == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select both date and time')),
                        );
                        return;
                      }
                      
                      isSubmitting.value = true;
                      await Future.delayed(const Duration(seconds: 2)); // Simulate API call
                      
                      if (context.mounted) {
                        isSubmitting.value = false;
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green, size: 80),
                                const SizedBox(height: 16),
                                const Text('Table Booked!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text(
                                  'Your table for ${guestsCount.value} on ${selectedDate.value!.day}/${selectedDate.value!.month} at ${selectedTime.value!.format(context)} is confirmed.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      // Reset form
                                      selectedDate.value = null;
                                      selectedTime.value = null;
                                      guestsCount.value = 2;
                                    },
                                    child: const Text('Great!'),
                                  ),
                                )
                              ],
                            ),
                          )
                        );
                      }
                    },
                    child: const Text('Confirm Booking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
          ].animate(interval: 50.ms).fade(duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut),
        ),
      ),
    );
  }
}
