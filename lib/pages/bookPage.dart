import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';

import 'reviewBookedPage.dart';

class BookPage extends StatefulWidget {
  final String carId;
  final String userId;

  const BookPage({
    super.key,
    required this.carId,
    required this.userId,
  });

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  Map<String, dynamic>? carData;
  bool isLoading = true;

  DateTime? startDate;
  DateTime? endDate;
  TimeOfDay? startTime;

  String imageUrl = "";
  String location = "";

  int selectedHours = 12;

  Map<DateTime, String> dateStatus = {};

  final locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCar();
    listenBookings();
    listenMaintenance();
  }

  // ================= NORMALIZE DATE =================
  DateTime normalize(DateTime d) {
    return DateTime(d.year, d.month, d.day);
  }

  // ================= CAPITALIZE =================
  String capitalizeWords(String text) {
    return text
        .toLowerCase()
        .split(" ")
        .map((word) =>
            word.isEmpty ? "" : word[0].toUpperCase() + word.substring(1))
        .join(" ");
  }

  // ================= COMPUTE END =================
  DateTime? getComputedEnd() {
    if (startDate == null || startTime == null || endDate == null) return null;

    DateTime start = DateTime(
      startDate!.year,
      startDate!.month,
      startDate!.day,
      startTime!.hour,
      startTime!.minute,
    );

    int days = endDate!.difference(startDate!).inDays + 1;
    int totalHours = selectedHours * days;

    return start.add(Duration(hours: totalHours));
  }

  // ================= LOAD CAR =================
  Future<void> loadCar() async {
    final doc = await FirebaseFirestore.instance
        .collection("cars")
        .doc(widget.carId)
        .get();

    final data = doc.data();

    setState(() {
      carData = data;
      imageUrl = data?["frontimage"] ?? "";
      isLoading = false;
    });
  }

  // ================= BOOKINGS =================
  void listenBookings() {
    FirebaseFirestore.instance
        .collection("booking")
        .where("carid", isEqualTo: widget.carId)
        .snapshots()
        .listen((snapshot) {

      Map<DateTime, String> temp = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();

        DateTime start = normalize(
            (data["startdatetime"] as Timestamp).toDate());
        DateTime end =
            normalize((data["enddatetime"] as Timestamp).toDate());

        final status =
            (data["status"] ?? "").toString().toLowerCase();

        if (status == "approved" || status == "reserved") {

          DateTime current = start;

          while (!current.isAfter(end)) {
            current = normalize(current);

            if (status == "approved") {
              temp[current] = "booked";
            } else {
              if (temp[current] != "booked") {
                temp[current] = "reserved";
              }
            }

            current = current.add(const Duration(days: 1));
          }

          // preparation days
          DateTime before =
              normalize(start.subtract(const Duration(days: 1)));
          DateTime after =
              normalize(end.add(const Duration(days: 1)));

          if (!temp.containsKey(before)) temp[before] = "preparation";
          if (!temp.containsKey(after)) temp[after] = "preparation";
        }
      }

      setState(() {
        dateStatus = temp;
      });
    });
  }

  // ================= MAINTENANCE =================
  void listenMaintenance() {
    FirebaseFirestore.instance
        .collection("maintenance")
        .where("carid", isEqualTo: widget.carId)
        .snapshots()
        .listen((snapshot) {

      Map<DateTime, String> temp = {...dateStatus};

      for (var doc in snapshot.docs) {
        final data = doc.data();

        DateTime start =
            normalize((data["startdate"] as Timestamp).toDate());
        DateTime end =
            normalize((data["enddate"] as Timestamp).toDate());

        DateTime current = start;

        while (!current.isAfter(end)) {
          current = normalize(current);

          if (temp[current] != "booked") {
            temp[current] = "maintenance";
          }

          current = current.add(const Duration(days: 1));
        }
      }

      setState(() {
        dateStatus = temp;
      });
    });
  }

  // ================= BLOCK =================
  bool isBlocked(DateTime date) {
    final d = normalize(date);
    final status = dateStatus[d];

    return status == "booked" ||
        status == "reserved" ||
        status == "preparation" ||
        status == "maintenance";
  }

  // ================= DATE PICK =================
  Future pickDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date == null) return;

    if (isBlocked(date)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Date not available")),
      );
      return;
    }

    if (!isStart && startDate != null && date.isBefore(startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("End date cannot be before start")),
      );
      return;
    }

    if (isStart && endDate != null && date.isAfter(endDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Start date cannot be after end")),
      );
      return;
    }

    setState(() {
      if (isStart) {
        startDate = date;
      } else {
        endDate = date;
      }
    });
  }

  // ================= TOTAL =================
  int computeTotal() {
    int base = selectedHours == 12 ? 1999 : 2999;

    int days = 1;
    if (startDate != null && endDate != null) {
      days = endDate!.difference(startDate!).inDays + 1;
    }

    return base * days;
  }

  // ================= REVIEW =================
  void goToReview() {
    if (startDate == null ||
        endDate == null ||
        startTime == null ||
        locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete all fields")),
      );
      return;
    }

    location = capitalizeWords(locationController.text);

    DateTime start = DateTime(
      startDate!.year,
      startDate!.month,
      startDate!.day,
      startTime!.hour,
      startTime!.minute,
    );

    DateTime end = getComputedEnd()!;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewBookedPage(
          carId: widget.carId,
          userId: widget.userId,
          carData: carData!,
          start: start,
          end: end,
          location: location,
          total: computeTotal(),
        ),
      ),
    );
  }

  // ================= CALENDAR =================
  Widget calendarWidget() {
    return TableCalendar(
      firstDay: DateTime.now(),
      lastDay: DateTime(2035),
      focusedDay: DateTime.now(),
      calendarBuilders: CalendarBuilders(
        defaultBuilder: (context, day, focusedDay) {
          final d = normalize(day);
          final status = dateStatus[d] ?? "available";

          Color color;
          String label;

          switch (status) {
            case "booked":
              color = Colors.red;
              label = "Booked";
              break;
            case "reserved":
              color = Colors.yellow;
              label = "Reserved";
              break;
            case "preparation":
              color = Colors.blue;
              label = "Prep";
              break;
            case "maintenance":
              color = Colors.brown;
              label = "Maint";
              break;
            default:
              color = Colors.green;
              label = "";
          }

          return Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("${day.day}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                if (label.isNotEmpty)
                  Text(label, style: const TextStyle(fontSize: 8)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    DateTime? computedEnd = getComputedEnd();

    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Book Car", style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [

            Image.network(imageUrl, height: 200, fit: BoxFit.cover),

            Container(
              margin: const EdgeInsets.all(15),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [

                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(
                      labelText: "Location",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  RadioListTile(
                    value: 12,
                    groupValue: selectedHours,
                    onChanged: (val) => setState(() => selectedHours = val!),
                    title: const Text("12 Hours - ₱1999"),
                  ),

                  RadioListTile(
                    value: 22,
                    groupValue: selectedHours,
                    onChanged: (val) => setState(() => selectedHours = val!),
                    title: const Text("22 Hours - ₱2999"),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(child: timeBox()),
                      const SizedBox(width: 8),
                      Expanded(child: dateBtn(true)),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: box(computedEnd == null
                            ? "End Time"
                            : TimeOfDay.fromDateTime(computedEnd)
                                .format(context)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: dateBtn(false)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  calendarWidget(),

                  const SizedBox(height: 10),

                  const Text(
                      "🟢 Available 🔴 Booked 🟡 Reserved 🔵 Preparation 🟤 Maintenance"),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: goToReview,
                    child: const Text("Continue"),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget timeBox() {
    return InkWell(
      onTap: () async {
        final t = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (t != null) setState(() => startTime = t);
      },
      child: box(startTime == null ? "Start Time" : startTime!.format(context)),
    );
  }

  Widget dateBtn(bool isStart) {
    DateTime? date = isStart ? startDate : endDate;

    return InkWell(
      onTap: () => pickDate(isStart),
      child: box(date == null
          ? (isStart ? "Start Date" : "End Date")
          : "${date.day}/${date.month}/${date.year}"),
    );
  }

  Widget box(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blueGrey),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: Text(text)),
    );
  }
}