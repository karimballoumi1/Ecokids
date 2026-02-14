# 🎮 Recycling Game - Visual Diagram

## Game Screen Layout

```
┌─────────────────────────────────────────────────────┐
│  🎮 RECYCLING GAME                                  │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Level 5    Score: 150    ⏰ 45s    ⏸️             │
│  ❤️❤️❤️                  🔥 5x COMBO              │
│                                                     │
├─────────────────────────────────────────────────────┤
│                                                     │
│            🍼 (Plastic Bottle - Blue)              │
│               ↓ [Falling]                          │
│                                                     │
│    🔋 (Battery - Yellow)    🥫 (Can - Grey)        │
│         ↓ [Falling]            ↓ [Falling]        │
│                                                     │
│                    📰 (Paper - Brown)              │
│                        ↓ [Falling]                 │
│                                                     │
│         🍾 (Glass Bottle - Green)                  │
│              ↓ [Falling]                           │
│                                                     │
├─────────────────────────────────────────────────────┤
│  RECYCLING BINS (Drag objects here)                │
├─────────────────────────────────────────────────────┤
│  ┌────┐  ┌────┐  ┌────┐  ┌────┐  ┌────┐           │
│  │ ♻️ │  │ 🔋 │  │ 📄 │  │ 🍷 │  │ ⚙️ │           │
│  │PLAS│  │BATT│  │PAPR│  │GLAS│  │METL│           │
│  │TIC │  │ERY │  │ER  │  │S   │  │AL  │           │
│  │🔵  │  │🟡  │  │🟤  │  │🟢  │  │⚪  │           │
│  └────┘  └────┘  └────┘  └────┘  └────┘           │
└─────────────────────────────────────────────────────┘
```

## Level Selection Screen

```
┌─────────────────────────────────────────────────────┐
│  ← RECYCLING GAME                                   │
├─────────────────────────────────────────────────────┤
│  ⭐ Total Score: 2,450      🔥 Max Combo: 15x      │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐           │
│  │  1   │  │  2   │  │  3   │  │  4   │           │
│  │ EASY │  │ EASY │  │ EASY │  │ EASY │           │
│  │⭐⭐⭐ │  │⭐⭐⭐ │  │⭐⭐☆ │  │⭐☆☆ │           │
│  │ ▶️   │  │ ▶️   │  │ ▶️   │  │ ▶️   │           │
│  │ 150  │  │ 175  │  │ 130  │  │  85  │           │
│  └──────┘  └──────┘  └──────┘  └──────┘           │
│                                                     │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐           │
│  │  5   │  │  6   │  │  7   │  │  8   │           │
│  │ EASY │  │ MED  │  │ MED  │  │ MED  │           │
│  │☆☆☆  │  │☆☆☆  │  │ 🔒   │  │ 🔒   │           │
│  │ ▶️   │  │ ▶️   │  │      │  │      │           │
│  │  --  │  │  --  │  │  --  │  │  --  │           │
│  └──────┘  └──────┘  └──────┘  └──────┘           │
│                                                     │
│  [... 12 more levels in grid ...]                  │
│                                                     │
└─────────────────────────────────────────────────────┘
```

## Game Flow Diagram

```
START
  ↓
┌─────────────────┐
│  HOME PAGE      │
│  Tap "PLAY NOW" │
└─────────────────┘
  ↓
┌─────────────────┐
│ LEVEL SELECTION │
│ Choose Level    │
└─────────────────┘
  ↓
┌─────────────────┐
│ LEVEL PREVIEW   │
│ See stats       │
│ Tap "START"     │
└─────────────────┘
  ↓
┌─────────────────┐
│ GAMEPLAY        │
│ • Objects fall  │
│ • Drag to bins  │
│ • Build combos  │
│ • Watch timer   │
└─────────────────┘
  ↓
┌─────────────────┐
│ LEVEL COMPLETE  │
│ • Calculate     │
│ • Award stars   │
│ • Save progress │
│ • Unlock next   │
└─────────────────┘
  ↓
┌─────────────────┐
│ BACK TO SELECT  │
│ Choose next     │
│ level           │
└─────────────────┘
```

## Object Falling Animation

```
Frame 1:         Frame 2:         Frame 3:
   🍼               .                .
   .                🍼               .
   .                .                🍼
   .                .                .
[bins]           [bins]           [bins]
```

## Drag and Drop Flow

```
Step 1: Object appears
    🍼 ← Falling object
    ↓

Step 2: Player drags
    🍼 ← Being dragged
    ↓ [Player holds]
    
Step 3: Hover over bin
    🍼
    ↓ [Over blue bin]
    [🔵 PLASTIC] ← Highlighted
    
Step 4: Drop
    ✅ Correct!
    +10 points
    Combo +1
```

## Scoring Visualization

```
Base Points:
┌─────────────────────────────┐
│ Plastic Bottle: 10 pts      │
│ AA Battery: 20 pts          │
│ Old Phone: 40 pts           │
└─────────────────────────────┘

Combo Bonus:
┌─────────────────────────────┐
│ 1st correct: +10 pts        │
│ 2nd correct: +10 +5 = 15    │
│ 3rd correct: +10 +10 = 20   │
│ 4th correct: +10 +15 = 25   │
│ ...                         │
└─────────────────────────────┘

Wrong Sort:
┌─────────────────────────────┐
│ ❌ Wrong bin                │
│ -1 life ❤️                  │
│ Combo reset to 0            │
│ No points                   │
└─────────────────────────────┘
```

## Star Rating System

```
⭐ 1 Star
├─────────────────┐
│ Score >= 50%    │
│ of target       │
└─────────────────┘

⭐⭐ 2 Stars
├─────────────────┐
│ Score >= 75%    │
│ of target       │
└─────────────────┘

⭐⭐⭐ 3 Stars
├─────────────────┐
│ Score >= 100%   │
│ of target       │
└─────────────────┘
```

## Category Color Matching

```
Object Color  →  Bin Color  →  Category
─────────────────────────────────────────
   🔵        →     🔵      →  PLASTIC
   🟡        →     🟡      →  BATTERY
   🟤        →     🟤      →  PAPER
   🟢        →     🟢      →  GLASS
   ⚪        →     ⚪      →  METAL
   🟢        →     🟢      →  ORGANIC
   🟣        →     🟣      →  ELECTRONIC
   🔴        →     🔴      →  HAZARDOUS
```

## Difficulty Progression

```
EASY (Levels 1-5)
┌──────────────────────┐
│ Speed: 0.7x - 0.9x   │
│ Categories: 1        │
│ Time: 50-60s         │
│ Objects: 5-8         │
└──────────────────────┘

MEDIUM (Levels 6-10)
┌──────────────────────┐
│ Speed: 1.0x - 1.2x   │
│ Categories: 2-4      │
│ Time: 45-60s         │
│ Objects: 8-12        │
└──────────────────────┘

HARD (Levels 11-15)
┌──────────────────────┐
│ Speed: 1.3x - 1.5x   │
│ Categories: 2-6      │
│ Time: 40-50s         │
│ Objects: 10-18       │
└──────────────────────┘

EXPERT (Levels 16-20)
┌──────────────────────┐
│ Speed: 1.6x - 2.0x   │
│ Categories: 6-8      │
│ Time: 50-70s         │
│ Objects: 20-35       │
└──────────────────────┘
```

## Level Unlock Logic

```
Level 1: ✅ Unlocked by default
    ↓ (Get 1+ stars)
Level 2: 🔓 Unlocked
    ↓ (Get 1+ stars)
Level 3: 🔓 Unlocked
    ↓ (Get 1+ stars)
Level 4: 🔓 Unlocked
    ↓
...
    ↓
Level 20: 🔓 Unlocked (after completing 19)
```

## Data Architecture

```
┌─────────────────────────────────────┐
│        RecyclingGameProvider        │
│  (State Management)                 │
├─────────────────────────────────────┤
│ • Current level                     │
│ • Score tracking                    │
│ • Lives counter                     │
│ • Timer                             │
│ • Combo system                      │
│ • Object spawning                   │
│ • Progress saving                   │
└─────────────────────────────────────┘
         ↓              ↓
    ┌─────────┐   ┌──────────┐
    │ Objects │   │  Levels  │
    │  Data   │   │   Data   │
    └─────────┘   └──────────┘
         ↓              ↓
    40 Objects     20 Levels
```

## Home Page Card

```
┌─────────────────────────────────────────┐
│  ♻️ RECYCLING GAME              🌟 NEW  │
├─────────────────────────────────────────┤
│                                         │
│  🌟 Recycling Challenge                 │
│  Sort 40 objects into recycling bins    │
│  across 20 levels!                      │
│                                         │
│  📦 40 Objects  📈 20 Levels  🎯 8 Cats │
│                                         │
│        ┌─────────────────┐              │
│        │  ▶️  PLAY NOW   │              │
│        └─────────────────┘              │
│                                         │
└─────────────────────────────────────────┘
```

## Complete Game Loop

```
               ┌───────────┐
               │   START   │
               └───────────┘
                     ↓
          ┌──────────────────────┐
          │  Objects Spawn       │
          │  (Random X position) │
          └──────────────────────┘
                     ↓
          ┌──────────────────────┐
          │  Objects Fall        │
          │  (Speed × deltaTime) │
          └──────────────────────┘
                     ↓
        ┌─────────────────────────┐
        │  Player Action?         │
        └─────────────────────────┘
          ↓           ↓          ↓
    ┌─────┐     ┌─────┐    ┌──────┐
    │Drag │     │Drop │    │Falls │
    │     │     │     │    │Off   │
    └─────┘     └─────┘    └──────┘
                  ↓            ↓
            ┌─────────┐   ┌────────┐
            │Correct? │   │-1 Life │
            └─────────┘   └────────┘
              ↓     ↓
         ┌────┐  ┌─────┐
         │ ✅ │  │ ❌  │
         └────┘  └─────┘
           ↓        ↓
      ┌────────┐ ┌──────┐
      │+Points │ │Reset │
      │+Combo  │ │Combo │
      └────────┘ └──────┘
           ↓        ↓
         ┌──────────────┐
         │  Continue?   │
         └──────────────┘
           ↓        ↓
      ┌────────┐ ┌────────┐
      │Time>0? │ │Lives>0?│
      └────────┘ └────────┘
           ↓        ↓
         ┌──────────────┐
         │ LEVEL END    │
         │ Award Stars  │
         │ Save Score   │
         └──────────────┘
```

---

## Quick Reference Icons

```
Lives:     ❤️❤️❤️
Timer:     ⏰
Score:     🎯
Combo:     🔥
Play:      ▶️
Pause:     ⏸️
Lock:      🔒
Unlock:    🔓
Stars:     ⭐⭐⭐
New:       🌟
```

## Object Categories Visual

```
🔵 PLASTIC          🟡 BATTERY
┌──────────┐       ┌──────────┐
│ 🍼 Bottle│       │ 🔋 AA    │
│ 🛍️ Bag   │       │ 🔋 AAA   │
│ 🥡 Box   │       │ 🚗🔋 Car │
│ 🥤 Cup   │       │ ⌚🔋 Watch│
└──────────┘       └──────────┘

🟤 PAPER            🟢 GLASS
┌──────────┐       ┌──────────┐
│ 📰 News  │       │ 🍾 Bottle│
│ 📦 Box   │       │ 🍷 Wine  │
│ 📕 Mag   │       │ 🫙 Jar   │
│ 👜 Bag   │       │ 🍺 Beer  │
└──────────┘       └──────────┘
```

---

**This visual guide shows how all the pieces fit together! 🎮**
