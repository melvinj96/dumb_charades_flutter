class GameSettings {
  final List<String> selectedLanguages;
  final List<String> selectedDecades;
  final List<String> selectedDifficulties;
  final int timerSeconds;

  GameSettings({
    required this.selectedLanguages,
    required this.selectedDecades,
    required this.selectedDifficulties,
    required this.timerSeconds,
  });
}