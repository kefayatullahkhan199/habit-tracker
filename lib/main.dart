import 'package:flutter/material.dart';

void main() {
  runApp(const HabitTrackerApp());
}

class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Habit Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xfff5f7fb),
        fontFamily: 'Arial',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final TextEditingController habitController = TextEditingController();

  List<String> habits = [];

  Set<String> completedHabits = {};

  int currentWeekOffset = 0;

  final List<String> days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  void addHabit() {

    if (habitController.text.trim().isEmpty) return;

    setState(() {
      habits.add(habitController.text.trim());
      habitController.clear();
    });
  }

  void deleteHabit(int index) {

    setState(() {
      habits.removeAt(index);
    });
  }

  void renameHabit(int index) {

    TextEditingController renameController =
    TextEditingController(text: habits[index]);

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          title: const Text("Rename Habit"),

          content: TextField(
            controller: renameController,

            decoration: const InputDecoration(
              hintText: "Enter new habit name",
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {

                if (renameController.text.trim().isEmpty) return;

                setState(() {
                  habits[index] = renameController.text.trim();
                });

                Navigator.pop(context);
              },

              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  int calculateStreak(String habit) {

    int streak = 0;

    for (int i = 6; i >= 0; i--) {

      String key = "$habit-$currentWeekOffset-$i";

      if (completedHabits.contains(key)) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  @override
  Widget build(BuildContext context) {

    double width = MediaQuery.of(context).size.width;

    bool isMobile = width < 700;

    int todayIndex = DateTime.now().weekday - 1;

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Habit Tracker",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        centerTitle: true,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            // TOP SECTION
            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),

              child: Column(
                children: [

                  Row(
                    children: [

                      Expanded(
                        child: TextField(
                          controller: habitController,

                          decoration: InputDecoration(
                            hintText: "Add a new habit",

                            filled: true,
                            fillColor: const Color(0xfff5f7fb),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      ElevatedButton(
                        onPressed: addHabit,

                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 18,
                          ),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),

                        child: const Text("Add"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // WEEK NAVIGATION
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [

                      IconButton(
                        onPressed: () {

                          setState(() {
                            currentWeekOffset--;
                          });

                        },

                        icon: const Icon(Icons.arrow_back_ios),
                      ),

                      Text(
                        currentWeekOffset == 0
                            ? "Current Week"
                            : currentWeekOffset < 0
                            ? "${currentWeekOffset.abs()} Week Ago"
                            : "$currentWeekOffset Week Ahead",

                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      IconButton(
                        onPressed: () {

                          setState(() {
                            currentWeekOffset++;
                          });

                        },

                        icon: const Icon(Icons.arrow_forward_ios),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: () {

                      setState(() {
                        currentWeekOffset = 0;
                      });

                    },

                    child: const Text("Back To This Week"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // EMPTY STATE
            if (habits.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [

                      Icon(
                        Icons.track_changes,
                        size: 100,
                        color: Colors.grey.shade400,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        "No habits yet",

                        style: TextStyle(
                          fontSize: isMobile ? 24 : 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Start building better routines today.",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: isMobile ? 15 : 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // GRID
            if (habits.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      // HEADER ROW
                      Row(
                        children: [

                          Container(
                            width: 220,
                            padding: const EdgeInsets.all(14),

                            child: const Text(
                              "Habits",

                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),

                          ...days.asMap().entries.map((entry) {

                            int index = entry.key;
                            String day = entry.value;

                            bool isToday =
                                currentWeekOffset == 0 &&
                                    index == todayIndex;

                            return Container(
                              width: 80,
                              padding: const EdgeInsets.all(14),

                              alignment: Alignment.center,

                              decoration: BoxDecoration(
                                color:
                                isToday
                                    ? Colors.blue.shade100
                                    : Colors.transparent,

                                borderRadius: BorderRadius.circular(12),
                              ),

                              child: Text(
                                day,

                                style: TextStyle(
                                  fontWeight: FontWeight.bold,

                                  color:
                                  isToday
                                      ? Colors.blue
                                      : Colors.black,
                                ),
                              ),
                            );
                          }),

                          const SizedBox(width: 30),

                          const Text(
                            "Streak",

                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // HABITS
                      ...habits.asMap().entries.map((entry) {

                        int index = entry.key;
                        String habit = entry.value;

                        int streak = calculateStreak(habit);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),

                          child: Row(
                            children: [

                              // HABIT NAME
                              Container(
                                width: 220,
                                padding: const EdgeInsets.all(14),

                                decoration: BoxDecoration(
                                  color: Colors.white,

                                  borderRadius: BorderRadius.circular(16),
                                ),

                                child: Row(
                                  children: [

                                    Expanded(
                                      child: Text(
                                        habit,

                                        overflow: TextOverflow.ellipsis,

                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),

                                    IconButton(
                                      onPressed: () {
                                        renameHabit(index);
                                      },

                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.orange,
                                      ),
                                    ),

                                    IconButton(
                                      onPressed: () {
                                        deleteHabit(index);
                                      },

                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // WEEK CELLS
                              ...List.generate(7, (i) {

                                String key =
                                    "$habit-$currentWeekOffset-$i";

                                bool isCompleted =
                                completedHabits.contains(key);

                                bool isToday =
                                    currentWeekOffset == 0 &&
                                        i == todayIndex;

                                return GestureDetector(

                                  onTap: () {

                                    if (currentWeekOffset > 0) return;

                                    setState(() {

                                      if (isCompleted) {
                                        completedHabits.remove(key);
                                      } else {
                                        completedHabits.add(key);
                                      }

                                    });
                                  },

                                  child: AnimatedContainer(
                                    duration: const Duration(
                                      milliseconds: 200,
                                    ),

                                    width: 80,
                                    height: 70,

                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),

                                    decoration: BoxDecoration(

                                      color:
                                      isCompleted
                                          ? Colors.green
                                          : isToday
                                          ? Colors.blue.shade50
                                          : Colors.white,

                                      borderRadius:
                                      BorderRadius.circular(16),

                                      border: Border.all(

                                        color:
                                        isCompleted
                                            ? Colors.green
                                            : isToday
                                            ? Colors.blue
                                            : Colors.grey.shade300,

                                        width: isToday ? 2 : 1,
                                      ),
                                    ),

                                    child: Icon(

                                      isCompleted
                                          ? Icons.check
                                          : Icons.add,

                                      color:
                                      isCompleted
                                          ? Colors.white
                                          : Colors.grey,
                                    ),
                                  ),
                                );
                              }),

                              const SizedBox(width: 20),

                              // STREAK
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),

                                decoration: BoxDecoration(

                                  color:
                                  streak >= 7
                                      ? Colors.green.shade100
                                      : streak >= 3
                                      ? Colors.orange.shade100
                                      : Colors.grey.shade200,

                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),

                                child: Text(
                                  "🔥 $streak",

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}