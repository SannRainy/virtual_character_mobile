abstract class ConvertToSpeechUseCase {
  Future<void> speakText(String text);
  Future<void> stopSpeaking();
  Future<void> setLanguage(String languageCode);
  Future<List<String>> getAvailableLanguages();
}