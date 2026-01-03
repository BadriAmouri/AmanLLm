# Atkinson Hyperlegible Font Integration

## Overview
The Aman LLM app now uses **Atkinson Hyperlegible Mono** font, a highly readable typeface designed for enhanced legibility and accessibility.

## Font Files

Located in `assets/fonts/`:
- `AtkinsonHyperlegibleMono-VariableFont_wght.ttf` - Regular font with variable weight
- `AtkinsonHyperlegibleMono-Italic-VariableFont_wght.ttf` - Italic variant with variable weight

## About Atkinson Hyperlegible

**Atkinson Hyperlegible** is a typeface created by the Braille Institute with a focus on:
- ✅ **Enhanced Legibility** - Greater legibility and readability for low vision readers
- ✅ **Character Differentiation** - Distinct letterforms that are easy to distinguish
- ✅ **Accessibility** - Designed with accessibility in mind
- ✅ **Clarity** - Excellent clarity at small sizes
- ✅ **Modern Design** - Clean, contemporary appearance

### Key Features:
- Unique character shapes reduce confusion between similar letters (like i, l, 1)
- Generous spacing for improved readability
- Clear distinction between uppercase and lowercase
- Enhanced legibility for people with low vision
- Free and open-source

## Configuration

### 1. pubspec.yaml
```yaml
fonts:
  - family: AtkinsonHyperlegible
    fonts:
      - asset: assets/fonts/AtkinsonHyperlegibleMono-VariableFont_wght.ttf
      - asset: assets/fonts/AtkinsonHyperlegibleMono-Italic-VariableFont_wght.ttf
        style: italic
```

### 2. app_theme.dart
```dart
static const String fontFamily = 'AtkinsonHyperlegible';
```

Applied globally in ThemeData:
```dart
ThemeData(
  fontFamily: fontFamily, // Applies AtkinsonHyperlegible to all widgets
  // ... other theme properties
)
```

## Variable Font Support

The Atkinson Hyperlegible Mono variable fonts support:
- **Weight (wght):** Adjustable weight from 400 (Regular) to 700 (Bold)

### Available Font Weights
- **Regular:** 400 (default)
- **Medium:** 500
- **Semi Bold:** 600
- **Bold:** 700

## Text Styles Using Atkinson Hyperlegible

All text styles in the app now use this font:

### Headings
```dart
AppTheme.heading1  // 32px, Bold (700)    - AtkinsonHyperlegible
AppTheme.heading2  // 28px, Bold (700)    - AtkinsonHyperlegible
AppTheme.heading3  // 24px, Semi-Bold (600) - AtkinsonHyperlegible
AppTheme.heading4  // 20px, Semi-Bold (600) - AtkinsonHyperlegible
```

### Body Text
```dart
AppTheme.bodyLarge   // 16px, Regular (400) - AtkinsonHyperlegible
AppTheme.bodyMedium  // 14px, Regular (400) - AtkinsonHyperlegible
AppTheme.bodySmall   // 12px, Regular (400) - AtkinsonHyperlegible
```

### Labels & Buttons
```dart
AppTheme.labelLarge    // 14px, Semi-Bold (600) - AtkinsonHyperlegible
AppTheme.labelMedium   // 12px, Medium (500)    - AtkinsonHyperlegible
AppTheme.labelSmall    // 10px, Medium (500)    - AtkinsonHyperlegible
AppTheme.buttonLarge   // 16px, Semi-Bold (600) - AtkinsonHyperlegible
AppTheme.buttonMedium  // 14px, Semi-Bold (600) - AtkinsonHyperlegible
```

## Where the Font is Applied

The Atkinson Hyperlegible font is now applied to ALL text in your app:

### Screens
- ✅ Splash Screen
- ✅ Onboarding Screens (all 3 pages)
- ✅ Welcome Screen
- ✅ Home Screen
- ✅ Chat Screen
- ✅ History Screen
- ✅ Profile Screen
- ✅ Settings Screen

### UI Elements
- ✅ All headings and titles
- ✅ All body text
- ✅ All button labels
- ✅ All input fields
- ✅ All dialogs and popups
- ✅ All navigation elements
- ✅ All list items
- ✅ All chips and tags

## Usage Examples

### Standard Text
```dart
Text(
  'Welcome to Aman',
  style: AppTheme.heading1, // Uses AtkinsonHyperlegible, Bold
)
```

### Custom Weight
```dart
Text(
  'Custom Text',
  style: AppTheme.bodyMedium.copyWith(
    fontWeight: FontWeight.w600, // Semi-Bold
  ),
)
```

### Italic Text
```dart
Text(
  'Emphasized Text',
  style: AppTheme.bodyMedium.copyWith(
    fontStyle: FontStyle.italic, // Uses italic variant
  ),
)
```

### Colored Text (maintains font)
```dart
Text(
  'Error Message',
  style: AppTheme.bodyMedium.copyWith(
    color: AppTheme.errorColor, // Red text, AtkinsonHyperlegible font
  ),
)
```

## Benefits for Your App

### 1. **Enhanced Accessibility**
- Better readability for users with low vision
- Clear character differentiation reduces reading errors
- Compliant with accessibility standards

### 2. **Professional Appearance**
- Modern, clean design
- Consistent typography throughout
- Unique, distinctive look

### 3. **Better User Experience**
- Easier to read, especially on mobile devices
- Less eye strain during extended use
- Clear text at all sizes

### 4. **Technical Benefits**
- Variable font = smaller file size
- Single file for multiple weights
- Excellent rendering on all platforms
- Smooth scaling

## Verification Steps

To see the new font in action:

1. **Clean the project:**
   ```bash
   flutter clean
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Restart the app completely:**
   - Don't use hot reload
   - Stop and restart the app
   - Font changes require a full restart

4. **Check all screens:**
   - Navigate through all screens
   - Verify font consistency
   - Test different text sizes

## Comparison: Roboto vs Atkinson Hyperlegible

| Feature | Roboto | Atkinson Hyperlegible |
|---------|--------|----------------------|
| Design Focus | General purpose | Accessibility & legibility |
| Character Distinction | Good | Excellent |
| Readability (low vision) | Good | Superior |
| Modern Look | Yes | Yes |
| Weight Range | 100-900 | 400-700 |
| Accessibility | Standard | Enhanced |

## Font License

**Atkinson Hyperlegible** is:
- ✅ Free to use
- ✅ Open source
- ✅ Commercial use allowed
- ✅ Created by Braille Institute
- ✅ No attribution required (but appreciated)

## Troubleshooting

### Font not showing?
1. Verify font files are in `assets/fonts/`
2. Check file names match exactly in `pubspec.yaml`
3. Run `flutter clean && flutter pub get`
4. Restart app completely (not hot reload)

### Font looks different on different devices?
- This is normal for variable fonts
- Different platforms may render slightly differently
- Core readability features remain consistent

### Want to adjust spacing?
```dart
Text(
  'Text with custom spacing',
  style: AppTheme.bodyMedium.copyWith(
    letterSpacing: 1.2, // Increase letter spacing
    height: 1.6, // Increase line height
  ),
)
```

## Resources

- **Braille Institute:** https://www.brailleinstitute.org/freefont
- **Font Features:** Enhanced character differentiation, increased spacing
- **Best For:** Chat apps, reading apps, accessibility-focused apps
- **Supports:** Multiple languages, extensive character set

## Notes

- Mono variant used for consistent character width
- Excellent for chat interfaces and code
- Maintains legibility at small sizes
- Perfect for mobile applications
- Designed specifically for enhanced readability

---

**Your app now uses one of the most accessible and readable fonts available!** 🎉
