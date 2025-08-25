class TranslationModel {
  final int? id;
  final String fromLang;
  final String toLang;
  final String inputText;
  final String translatedText;
  bool isLiked;
  final DateTime createdAt;

  TranslationModel({
    this.id,
    required this.fromLang,
    required this.toLang,
    required this.inputText,
    required this.translatedText,
    this.isLiked = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'fromLang': fromLang,
    'toLang': toLang,
    'inputText': inputText,
    'translatedText': translatedText,
    'isLiked': isLiked ? 1 : 0,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  factory TranslationModel.fromMap(Map<String, dynamic> map) =>
      TranslationModel(
        id: map['id'] as int?,
        fromLang: map['fromLang'] as String,
        toLang: map['toLang'] as String,
        inputText: map['inputText'] as String,
        translatedText: map['translatedText'] as String,
        isLiked: (map['isLiked'] as int) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      );
}
