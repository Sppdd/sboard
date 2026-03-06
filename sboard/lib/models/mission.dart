class Mission {
  final String id;
  final String title;
  final String difficulty;
  final String description;
  final String aiPersona;
  final String situation;
  final List<String> objectives;
  final String category;
  final String emoji;

  const Mission({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.description,
    required this.aiPersona,
    required this.situation,
    required this.objectives,
    required this.category,
    required this.emoji,
  });

  static const List<Mission> all = [
    Mission(
      id: 'say_hello',
      title: 'Say Hello',
      difficulty: 'Easy',
      description: 'Practice greeting someone and introducing yourself.',
      aiPersona: 'Friendly Neighbor',
      situation:
          'You just moved to a new neighborhood and your friendly neighbor '
          'comes to say hi at your door.',
      objectives: [
        'Say hello or hi',
        'Tell them your name',
        'Ask how they are doing',
      ],
      category: 'greetings',
      emoji: '👋',
    ),
    Mission(
      id: 'how_do_you_feel',
      title: 'How Do You Feel?',
      difficulty: 'Easy',
      description: 'Practice expressing your emotions and feelings.',
      aiPersona: 'Kind School Counselor',
      situation:
          'You are sitting in the school counselor\'s cozy office. '
          'They want to check in and see how you are feeling today.',
      objectives: [
        'Name at least one feeling',
        'Explain why you feel that way',
        'Ask the counselor how they feel',
      ],
      category: 'feelings',
      emoji: '😊',
    ),
    Mission(
      id: 'i_want',
      title: 'I Want...',
      difficulty: 'Easy',
      description: 'Practice asking for something you want.',
      aiPersona: 'Cheerful Toy Shop Owner',
      situation:
          'You walk into a colorful toy shop full of amazing toys. '
          'The shop owner greets you and asks what you are looking for.',
      objectives: [
        'Say what toy or item you want',
        'Use the word "please"',
        'Say "thank you" when offered help',
      ],
      category: 'requests',
      emoji: '🧸',
    ),
    Mission(
      id: 'my_morning',
      title: 'My Morning',
      difficulty: 'Medium',
      description: 'Describe what you do in the morning.',
      aiPersona: 'Breakfast Buddy',
      situation:
          'Your fun breakfast buddy wants to hear all about your morning '
          'routine — from waking up to getting ready for the day.',
      objectives: [
        'Describe at least two morning activities',
        'Tell what you had or want for breakfast',
        'Use time words like "first" or "then"',
      ],
      category: 'routines',
      emoji: '🌅',
    ),
    Mission(
      id: 'at_the_playground',
      title: 'At the Playground',
      difficulty: 'Medium',
      description: 'Practice talking to a new friend at the playground.',
      aiPersona: 'New Friend',
      situation:
          'You are at the playground and another kid comes up to you. '
          'They look friendly and want to play together.',
      objectives: [
        'Introduce yourself',
        'Ask what they want to play',
        'Suggest a game or activity',
      ],
      category: 'social',
      emoji: '🛝',
    ),
    Mission(
      id: 'snack_time',
      title: 'Snack Time',
      difficulty: 'Medium',
      description: 'Order a snack and a drink.',
      aiPersona: 'Friendly Cafeteria Helper',
      situation:
          'It is snack time at school and the cafeteria helper is ready '
          'to give you your snack. You need to tell them what you want.',
      objectives: [
        'Ask for a snack',
        'Ask for a drink',
        'Say "please" and "thank you"',
      ],
      category: 'requests',
      emoji: '🍎',
    ),
    Mission(
      id: 'show_and_tell',
      title: 'Show and Tell',
      difficulty: 'Hard',
      description: 'Describe your favorite thing to the class.',
      aiPersona: 'Curious Classmate',
      situation:
          'It is show-and-tell day at school. Your classmate is really '
          'excited to hear about your favorite thing.',
      objectives: [
        'Name your favorite thing',
        'Describe what it looks like',
        'Explain why you like it',
        'Answer a question about it',
      ],
      category: 'social',
      emoji: '⭐',
    ),
    Mission(
      id: 'feeling_scared',
      title: 'When I Feel Scared',
      difficulty: 'Hard',
      description: 'Practice talking about what scares you and what helps.',
      aiPersona: 'Caring Teacher',
      situation:
          'Your teacher noticed you seem a little worried. They sit down '
          'next to you and want to help you feel better.',
      objectives: [
        'Name something that scares or worries you',
        'Describe how it makes you feel',
        'Tell what helps you feel better',
        'Ask for help or comfort',
      ],
      category: 'feelings',
      emoji: '🫂',
    ),
  ];

  static List<Mission> byCategory(String category) =>
      all.where((m) => m.category == category).toList();

  static List<Mission> byDifficulty(String difficulty) =>
      all.where((m) => m.difficulty == difficulty).toList();

  static Mission? byId(String id) {
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }
}
