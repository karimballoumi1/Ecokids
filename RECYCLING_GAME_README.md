# 🌍 Recycling Game - Educational Game

## Overview
An interactive educational game that teaches players about proper recycling and waste management through engaging gameplay. Sort 40 different objects into their correct recycling bins across 20 challenging levels!

## 🎮 Game Features

### 40+ Recyclable Objects
The game includes diverse items across 8 categories:

1. **Plastic** (8 items)
   - Plastic bottles, bags, containers, cups, straws, wrappers, toys, shampoo bottles

2. **Battery** (5 items)
   - AA, AAA, car battery, watch battery, phone battery

3. **Paper** (7 items)
   - Newspaper, cardboard boxes, magazines, paper bags, office paper, pizza boxes, egg cartons

4. **Glass** (6 items)
   - Glass bottles, wine bottles, jars, beer bottles, perfume bottles, glass cups

5. **Metal** (5 items)
   - Aluminum cans, tin cans, aluminum foil, metal hangers, metal scraps

6. **Organic** (4 items)
   - Apple cores, banana peels, vegetable scraps, coffee grounds

7. **Electronic** (3 items)
   - Old phones, computer mice, USB cables

8. **Hazardous** (2 items)
   - Paint cans, cleaning products

### 20 Progressive Levels

#### Beginner (Levels 1-5) - Easy
- Level 1: Getting Started - Learn plastic recycling
- Level 2: Paper Power - Sort paper and cardboard
- Level 3: Glass Class - Handle glass items
- Level 4: Mixed Basics - Combine plastic and paper
- Level 5: Metal Madness - Collect metal items

#### Intermediate (Levels 6-10) - Medium
- Level 6: Battery Challenge - Sort different batteries
- Level 7: Triple Threat - Three material types
- Level 8: Organic Origin - Compost organic waste
- Level 9: Speed Sorting - Fast-paced recycling
- Level 10: Four Forces - Master four materials

#### Advanced (Levels 11-15) - Hard
- Level 11: E-Waste Expert - Handle electronics
- Level 12: Hazard Zone - Sort hazardous materials
- Level 13: Five Star Sorting - Five categories
- Level 14: Time Crunch - Race against time
- Level 15: Battery Storm - Special waste handling

#### Expert (Levels 16-20) - Expert
- Level 16: Ultimate Mix - Six different types
- Level 17: Speed Demon - Maximum speed
- Level 18: Perfect Precision - No mistakes
- Level 19: Total Chaos - Seven categories
- Level 20: Recycling Master - Ultimate challenge

## 🎯 Gameplay Mechanics

### Core Gameplay
- Objects fall from the top of the screen
- Drag and drop objects into the correct recycling bins
- Each correct sort earns points
- Wrong sorts lose lives (3 lives per level)
- Complete levels before time runs out

### Scoring System
- Base points per object (5-50 points)
- Combo multiplier (consecutive correct sorts)
- Bonus points for speed
- Star ratings (1-3 stars per level)

### Progression
- Complete levels to unlock the next ones
- Earn stars based on performance
- Track high scores for each level
- Build combos for bonus points

## 📱 Technical Implementation

### File Structure
```
lib/games/recycling_game/
├── models/
│   ├── recyclable_object.dart    # Object and category definitions
│   └── game_level.dart           # Level configuration
├── data/
│   ├── objects_data.dart         # 40 recyclable objects
│   └── levels_data.dart          # 20 game levels
├── providers/
│   └── recycling_game_provider.dart  # Game state management
├── screens/
│   ├── level_selection_screen.dart   # Level grid UI
│   └── recycling_game_screen.dart    # Main gameplay
└── recycling_game_launcher.dart      # Entry point
```

### Key Components

#### RecyclableObject
- Unique ID and name (English + Arabic)
- Category classification
- 3D model path (icon for now)
- Color and visual properties
- Point values
- Descriptions

#### GameLevel
- Progressive difficulty system
- Configurable time limits
- Category restrictions
- Speed multipliers
- Target scores

#### RecyclingGameProvider
- Real-time game state
- Object spawning system
- Collision detection
- Score tracking
- Progress persistence
- Combo system

## 🚀 How to Use

### Integration
```dart
import 'package:sqlite_flutter_crud/games/recycling_game_launcher.dart';

// Launch the game from anywhere in your app
RecyclingGameLauncher.launch(context);
```

### Requirements
- Flutter 3.1.1+
- Provider package (already included)
- Shared Preferences (already included)

## 🌟 Features

### Educational Value
- ✅ Teaches proper recycling habits
- ✅ Categorizes waste types
- ✅ Promotes environmental awareness
- ✅ Suitable for all ages

### Game Design
- ✅ Progressive difficulty curve
- ✅ Immediate visual feedback
- ✅ Rewarding progression system
- ✅ Bilingual support (English/Arabic)

### User Experience
- ✅ Intuitive drag-and-drop controls
- ✅ Beautiful gradient UI
- ✅ Smooth animations
- ✅ Real-time statistics
- ✅ Persistent progress

## 🎨 Visual Design

### Color Coding
Each recycling category has a distinct color:
- 🔵 **Plastic** - Blue
- 🟡 **Battery** - Yellow
- 🟤 **Paper** - Brown
- 🟢 **Glass** - Green
- ⚪ **Metal** - Grey
- 🟢 **Organic** - Dark Green
- 🟣 **Electronic** - Purple
- 🔴 **Hazardous** - Red

### Difficulty Colors
- 🟢 **Easy** - Green
- 🟠 **Medium** - Orange
- 🔴 **Hard** - Red
- 🟣 **Expert** - Purple

## 📊 Progress Tracking

### Saved Data
- Total score across all games
- Maximum combo achieved
- Stars earned per level (1-3)
- High score per level
- Level unlock status

### Statistics
- Score tracking
- Combo counter
- Lives remaining
- Time remaining
- Current level

## 🎓 Learning Outcomes

Players will learn:
1. Different types of recyclable materials
2. Proper waste segregation
3. Environmental responsibility
4. Quick decision-making
5. Category recognition

## 🔮 Future Enhancements

Potential additions:
- [ ] Actual 3D models for objects
- [ ] Sound effects and music
- [ ] Leaderboards
- [ ] Achievements system
- [ ] Power-ups and special items
- [ ] Multiplayer mode
- [ ] More languages
- [ ] Educational facts between levels
- [ ] AR mode for real object scanning

## 📝 Game Balance

### Level Progression
- **Levels 1-5**: Single category, slower speed
- **Levels 6-10**: Multiple categories, medium speed
- **Levels 11-15**: Advanced categories, faster speed
- **Levels 16-20**: All categories, maximum speed

### Difficulty Scaling
- Object count: 5 → 35 objects
- Time limit: 40 → 70 seconds
- Speed multiplier: 0.7x → 2.0x
- Categories: 1 → 8 categories

## 🏆 Achievement Ideas

Future achievements to implement:
- **Eco Warrior** - Complete all 20 levels
- **Perfect Sort** - Get 3 stars on all levels
- **Speed Demon** - Complete a level in under 30 seconds
- **Combo Master** - Achieve a 50x combo
- **Category Expert** - Master all 8 categories
- **Zero Waste** - Complete 10 levels without losing a life

## 🌐 Bilingual Support

All text elements support:
- **English** - Primary language
- **العربية** - Arabic language

Includes:
- Level titles
- Object names
- Category names
- Instructions
- UI elements

## 📖 Credits

Game designed to promote:
- Environmental education
- Sustainable living
- Waste management awareness
- Eco-friendly habits

---

**Have fun while learning to save the planet! 🌍♻️**
