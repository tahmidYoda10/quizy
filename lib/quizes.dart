import 'dart:ui';

import 'package:flutter/material.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

class UserAnswer {
  final QuizQuestion question;
  final int selectedIndex;

  const UserAnswer({
    required this.question,
    required this.selectedIndex,
  });

  bool get isCorrect => selectedIndex == question.correctIndex;
}

const List<QuizQuestion> quizQuestions = [
  QuizQuestion(
    question: 'Flutter কোন কোম্পানি তৈরি করেছে?',
    options: ['Apple', 'Google', 'Microsoft', 'Meta'],
    correctIndex: 1,
  ),
  QuizQuestion(
    question: 'Dart কোন ধরনের language?',
    options: [
      'Programming Language',
      'Database',
      'Operating System',
      'Web Browser',
    ],
    correctIndex: 0,
  ),
  QuizQuestion(
    question: 'বাংলাদেশের রাজধানী কোনটি?',
    options: ['Chattogram', 'Khulna', 'Dhaka', 'Sylhet'],
    correctIndex: 2,
  ),
  QuizQuestion(
    question: '2 + 8 = কত?',
    options: ['10', '12', '8', '6'],
    correctIndex: 0,
  ),
  QuizQuestion(
    question: 'সূর্য কোন দিকে উদয় হয়?',
    options: ['পশ্চিম', 'উত্তর', 'দক্ষিণ', 'পূর্ব'],
    correctIndex: 3,
  ),
];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  int? selectedIndex;
  int score = 0;
  final List<UserAnswer> answers = [];

  QuizQuestion get currentQuestion => quizQuestions[currentIndex];

  void selectAnswer(int index) {
    if (selectedIndex != null) return;

    setState(() {
      selectedIndex = index;
      if (index == currentQuestion.correctIndex) {
        score++;
      }
      answers.add(
        UserAnswer(question: currentQuestion, selectedIndex: index),
      );
    });
  }

  void nextQuestion() {
    if (selectedIndex == null) return;

    if (currentIndex == quizQuestions.length - 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(score: score, answers: answers),
        ),
      );
      return;
    }

    setState(() {
      currentIndex++;
      selectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = currentQuestion;
    final progress = (currentIndex + 1) / quizQuestions.length;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _TopPill(label: 'Question ${currentIndex + 1}/5'),
                    const SizedBox(width: 10),
                    _TopPill(label: 'Score: $score'),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: progress,
                    backgroundColor: Colors.white.withOpacity(0.10),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF56E0C5)),
                  ),
                ),
                const SizedBox(height: 24),
                GlassCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'প্রশ্ন ${currentIndex + 1}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.72),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        question.question,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.35,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: question.options.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return OptionTile(
                        label: String.fromCharCode(65 + index),
                        text: question.options[index],
                        state: optionState(index),
                        onTap: () => selectAnswer(index),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedIndex == null ? null : nextQuestion,
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: Colors.white.withOpacity(0.15),
                      disabledForegroundColor: Colors.white.withOpacity(0.45),
                      backgroundColor: const Color(0xFF56E0C5),
                      foregroundColor: const Color(0xFF0F132A),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      currentIndex == quizQuestions.length - 1
                          ? 'See Result'
                          : 'Next Question',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  OptionVisualState optionState(int index) {
    if (selectedIndex == null) return OptionVisualState.normal;

    if (index == currentQuestion.correctIndex) {
      return OptionVisualState.correct;
    }

    if (index == selectedIndex) {
      return OptionVisualState.wrong;
    }

    return OptionVisualState.normal;
  }
}

class ResultScreen extends StatelessWidget {
  final int score;
  final List<UserAnswer> answers;

  const ResultScreen({
    super.key,
    required this.score,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    final total = answers.length;
    final wrongAnswers = answers.where((answer) => !answer.isCorrect).toList();

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        height: 112,
                        width: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF56E0C5), Color(0xFF7C5CFF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF56E0C5).withOpacity(0.22),
                              blurRadius: 26,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '$score/$total',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Quiz Finished!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Total Score: $score\nWrong Answers: ${wrongAnswers.length}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.80),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: SummaryBox(
                              title: 'Correct',
                              value: '$score',
                              color: const Color(0xFF2BCB7B),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryBox(
                              title: 'Wrong',
                              value: '${wrongAnswers.length}',
                              color: const Color(0xFFFF5E7A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: wrongAnswers.isEmpty
                        ? const Center(
                      child: Text(
                        'You did it all twin',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Wrong Answers & Correct Answers',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            itemCount: wrongAnswers.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final answer = wrongAnswers[index];
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.08),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      answer.question.question,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Your Answer: ${answer.question.options[answer.selectedIndex]}',
                                      style: const TextStyle(
                                        color: Color(0xFFFF7A93),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Correct Answer: ${answer.question.options[answer.question.correctIndex]}',
                                      style: const TextStyle(
                                        color: Color(0xFF69E3AA),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF20124D),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum OptionVisualState { normal, correct, wrong }

class OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final OptionVisualState state;
  final VoidCallback onTap;

  const OptionTile({
    super.key,
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCorrect = state == OptionVisualState.correct;
    final bool isWrong = state == OptionVisualState.wrong;

    final Color backgroundColor = isCorrect
        ? const Color(0xFF1E8E62)
        : isWrong
        ? const Color(0xFFB83D58)
        : Colors.white.withOpacity(0.08);

    final Color borderColor = isCorrect
        ? const Color(0xFF69E3AA)
        : isWrong
        ? const Color(0xFFFF8CA2)
        : Colors.white.withOpacity(0.10);

    final Color badgeColor = isCorrect
        ? const Color(0xFF69E3AA).withOpacity(0.18)
        : isWrong
        ? const Color(0xFFFF8CA2).withOpacity(0.20)
        : Colors.white.withOpacity(0.09);

    final IconData trailingIcon = isCorrect
        ? Icons.check_circle_rounded
        : isWrong
        ? Icons.cancel_rounded
        : Icons.arrow_forward_ios_rounded;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  trailingIcon,
                  color: Colors.white,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SummaryBox extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const SummaryBox({
    super.key,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.26)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.78),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopPill extends StatelessWidget {
  final String label;

  const _TopPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B1020),
            Color(0xFF1D1446),
            Color(0xFF3E1F7A),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -30,
            child: _glowCircle(
              size: 180,
              color: const Color(0xFF4DD8FF).withOpacity(0.18),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -20,
            child: _glowCircle(
              size: 220,
              color: const Color(0xFF8A63FF).withOpacity(0.18),
            ),
          ),
          Positioned(
            top: 220,
            left: -50,
            child: _glowCircle(
              size: 140,
              color: const Color(0xFFFF6BAA).withOpacity(0.12),
            ),
          ),
          child,
        ],
      ),
    );
  }

  static Widget _glowCircle({required double size, required Color color}) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
