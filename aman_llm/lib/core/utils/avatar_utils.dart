// lib/core/utils/avatar_utils.dart

/// Utility class for avatar-related operations
class AvatarUtils {
  AvatarUtils._();
  
  /// Check if a string is likely an emoji
  /// This is a simple check - emojis typically have Unicode values > 0x1F000
  static bool isEmoji(String? text) {
    if (text == null || text.isEmpty) return false;
    
    // Check if it's a URL
    if (text.startsWith('http://') || text.startsWith('https://')) {
      return false;
    }
    
    // Check if the string is very short (emojis are typically 1-2 characters)
    if (text.length > 10) return false;
    
    // Check if it contains emoji unicode ranges
    final runes = text.runes.toList();
    if (runes.isEmpty) return false;
    
    // Common emoji ranges:
    // 0x1F300 - 0x1F9FF: Miscellaneous Symbols and Pictographs, Emoticons, etc.
    // 0x2600 - 0x26FF: Miscellaneous Symbols
    // 0x2700 - 0x27BF: Dingbats
    for (var rune in runes) {
      if ((rune >= 0x1F300 && rune <= 0x1F9FF) ||
          (rune >= 0x2600 && rune <= 0x26FF) ||
          (rune >= 0x2700 && rune <= 0x27BF) ||
          (rune >= 0x1F600 && rune <= 0x1F64F) || // Emoticons
          (rune >= 0x1F680 && rune <= 0x1F6FF) || // Transport and Map
          (rune >= 0x1F900 && rune <= 0x1F9FF)) { // Supplemental Symbols
        return true;
      }
    }
    
    return false;
  }
  
  /// Check if a string is a valid URL
  static bool isUrl(String? text) {
    if (text == null || text.isEmpty) return false;
    return text.startsWith('http://') || text.startsWith('https://');
  }
  
  /// Get initials from a name
  static String getInitials(String? name) {
    if (name == null || name.isEmpty) return '?';
    
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    
    if (parts.length == 1) {
      return parts[0].substring(0, 1).toUpperCase();
    }
    
    return (parts[0].substring(0, 1) + parts[parts.length - 1].substring(0, 1))
        .toUpperCase();
  }
}
