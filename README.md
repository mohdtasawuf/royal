# Royal Conquest

*A New Era of Chess Begins*

Royal Conquest is a modern chess game built with Flutter and Flame engine, featuring strategic gameplay with AI opponents, beautiful visuals, and immersive audio feedback.

## Features

### Core Gameplay
- **Full Chess Implementation**: Complete chess rules including castling, en passant, pawn promotion
- **AI Opponents**: Three difficulty levels (Easy, Medium, Hard) with strategic AI
- **Two-Player Mode**: Local multiplayer on the same device
- **Visual Feedback**: Move highlights, capture indicators, illegal move animations
- **Audio System**: Background music, sound effects, haptic feedback
- **Elegant UI**: Modern design with smooth animations and transitions

### Polish & Presentation
- **Animated Intro Sequence**: Branding experience with title reveal
- **Professional Board**: High-contrast chess board with notation (a-h, 1-8)
- **Custom Chess Pieces**: Detailed piece designs with clear visual hierarchy
- **Game Over Screen**: Beautiful victory/defeat screens with animations
- **Settings Panel**: Audio controls, haptic feedback, intro reset

## Game Rules

Royal Conquest follows standard chess rules with these key features:

### Basic Movement
- All pieces move according to their traditional chess patterns
- Pawns move forward two squares on first move, then one square thereafter
- En passant capture available for pawns
- Castling: King-side and queen-side castling with proper conditions

### Special Rules
- **Pawn Promotion**: Pawns promote to Queen, Rook, Bishop, or Knight upon reaching the 8th rank
- **100-Move Rule**: Game ends in a draw if 100 moves occur without capture or pawn move
- **Check/Checkmate**: Standard check and checkmate detection
- **Turn-Based**: Alternating white and black turns

### Victory Conditions
- **Checkmate**: Opponent's king is in check and cannot escape
- **Stalemate**: No legal moves available and king is not in check
- **Resignation**: Players can resign during their turn
- **100-Move Draw**: Automatic draw if move limit reached

## Controls

### Touch/Mouse
- **Drag and Drop**: Intuitive piece movement with visual feedback
- **Tap to Select**: Alternative control method for accessibility
- **Visual Highlights**: Shows valid moves and capture opportunities
- **Illegal Move Feedback**: Shake animation and snap-back

### Keyboard (Desktop)
- **Arrow Keys**: Navigate board cursor
- **Enter**: Select/deselect piece
- **Space**: Confirm move

## Audio & Haptics

### Sound Effects
- **Piece Movement**: Smooth move confirmation sounds
- **Capture Sounds**: Satisfying capture feedback
- **Illegal Moves**: Clear error indication
- **Game Over**: Victory and defeat sounds
- **UI Interactions**: Button clicks and navigation sounds

### Background Music
- **Strategic Ambient**: Calm, focus-enhancing background music
- **Seamless Loop**: Continuous playback without interruption
- **Volume Control**: Adjustable music and sound effect volumes

### Haptic Feedback
- **Capture Vibration**: Short pulse on successful captures
- **Error Feedback**: Vibration on illegal moves
- **Toggle Option**: Can be disabled in settings

## Technical Implementation

### Framework & Engine
- **Flutter**: Cross-platform UI framework
- **Flame**: 2D game engine for smooth graphics and animations
- **Custom Chess Engine**: Core game logic and move validation

### Architecture
- **Component-Based**: Modular piece and board components
- **Audio Manager**: Centralized audio system with pooling
- **Settings Persistence**: SharedPreferences for user preferences
- **Object Pooling**: Optimized piece rendering and memory usage

### Performance Optimizations
- **Efficient Rendering**: Object pooling for pieces and effects
- **Smart Refresh**: Only update changed board positions
- **Asset Management**: Optimized loading and caching
- **Cross-Platform**: Consistent performance across Android, iOS, and Desktop

## Platform Support

### Mobile
- **Android**: Optimized for various screen sizes and aspect ratios
- **iOS**: Native performance with smooth animations
- **Touch Controls**: Intuitive drag-and-drop interface

### Desktop
- **Windows**: Full keyboard and mouse support
- **Linux**: Cross-platform compatibility
- **macOS**: Native performance optimizations

## Assets & Credits

### Visual Assets
- **Chess Pieces**: Custom-designed pieces with clear visual hierarchy
- **Board Design**: Professional color scheme with high contrast
- **UI Components**: Modern buttons, panels, and interactive elements
- **Background**: Subtle gradients and textures

### Audio Assets
- **Background Music**: Royalty-free strategic compositions
- **Sound Effects**: Custom-designed for game actions
- **License**: All assets are CC0 or royalty-free licensed

### Asset Sources
- **Chess Pieces**: Custom programmatic rendering (ChessPainter class)
- **Sound System**: Audioplayers with vibration integration
- **UI Framework**: Flutter Material Design with custom styling

## Getting Started

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Dart compatible development environment
- Git for version control

### Installation
1. Clone the repository
2. Navigate to the project directory
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```

### Build Commands
- **Debug Build**: `flutter run`
- **Release Build**: `flutter build apk --release`
- **Web Build**: `flutter build web`
- **Desktop Build**: `flutter build windows` / `flutter build macos`

## Development

### Project Structure
```dart
lib/
├── components/          # Game components (board, pieces)
├── services/            # Audio and utility services
├── screens/             # UI screens (intro, menu)
├── utils/               # Helper utilities (chess painter)
├── main.dart             # App entry point
└── game_view.dart         # Core game logic
```

### Key Classes
- **BoardFlameGame**: Main game class with Flame integration
- **BoardComponent**: Chess board rendering and interaction
- **PieceComponent**: Individual chess pieces with drag-and-drop
- **AudioManager**: Centralized audio system
- **ChessPainter**: Custom piece rendering utility

## Known Issues & Limitations

### Current Limitations
- **No Multiplayer**: Local two-player only (no network multiplayer)
- **AI Difficulty**: AI is challenging but not grandmaster level
- **Sound Assets**: Placeholder sounds (production assets to be added)
- **Visual Assets**: Programmatically generated pieces (production assets to be added)

### Future Enhancements
- **Online Multiplayer**: Networked gameplay with matchmaking
- **Advanced AI**: Machine learning-based AI with adaptive difficulty
- **More Themes**: Additional board and piece themes
- **Tournaments**: Swiss-system tournament support
- **Replay System**: Save and replay games

## License

This project is open-source and available under the MIT License.

### Attribution
- **Game Engine**: Built with Flame and Flutter
- **Audio**: Uses audioplayers and vibration packages
- **Icons**: Material Design Icons and custom game icons

## Contributing

We welcome contributions! Please feel free to:
- Report bugs and issues
- Suggest new features
- Improve documentation
- Submit pull requests

### Development Guidelines
- Follow Flutter and Dart best practices
- Maintain clean, readable code
- Test across multiple platforms
- Document new features and changes

---

**Strategy evolves. Kings rebel.** ♔
