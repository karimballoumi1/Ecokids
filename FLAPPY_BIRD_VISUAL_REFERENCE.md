# 🎮 Flappy Bird - Visual Reference

## Game Preview

The game implementation is based on the reference image provided, featuring:

### 🐦 Bird Character
- **Color:** Blue (similar to the reference)
- **Style:** Cartoon-style with simple features
- **Animation:** Rotates based on velocity (tilts up when flapping, down when falling)
- **Size:** 40px diameter

### 🏗️ Pipes
- **Color:** Dark blue/gray (matching the reference)
- **Style:** Vertical pipes with caps at the top
- **Gap:** Variable based on level (180px → 110px)
- **Movement:** Scroll left, optional vertical oscillation at higher levels

### 🌅 Background
- **Sky:** Light blue gradient
- **Clouds:** White decorative clouds
- **Ground:** Beige/brown earth with green grass layer

### 🎮 Game Layout
```
┌─────────────────────────┐
│  ⭐ Score    🎯 Level   │ ← Overlay (Top)
│                         │
│     ☁️         ☁️       │ ← Sky + Clouds
│                         │
│         🐦              │ ← Bird
│                         │
│   🏗️           🏗️      │ ← Pipes
│                         │
│   🏗️           🏗️      │
│                         │
│━━━━━━━━━━━━━━━━━━━━━━━│ ← Ground
└─────────────────────────┘
```

## Screen Layouts

### Start Screen
```
┌─────────────────────────┐
│                         │
│    FLAPPY BIRD         │ ← Title (Orange)
│                         │
│   ┌─────────────┐      │
│   │ HIGH SCORE  │      │ ← High Score Card
│   │    123      │      │
│   └─────────────┘      │
│                         │
│   ┌─────────────┐      │
│   │  👆         │      │
│   │ TAP TO FLAP │      │ ← Instructions
│   │   ...       │      │
│   └─────────────┘      │
│                         │
│  [TAP TO START]        │ ← Start Button (Green)
│                         │
└─────────────────────────┘
```

### Game Play Screen
```
┌─────────────────────────┐
│ ⭐ 12      LEVEL 3     │ ← Score & Level
│            Smaller Gap  │
│                         │
│     ☁️       ☁️        │
│                🐦      │
│   🏗️                  │
│          🏗️           │
│   🏗️                  │
│          🏗️           │
│━━━━━━━━━━━━━━━━━━━━━━━│
└─────────────────────────┘
```

### Game Over Screen
```
┌─────────────────────────┐
│                         │
│   ┌─────────────────┐  │
│   │   GAME OVER    │  │ ← Modal
│   │                │  │
│   │ 🌟 NEW HIGH! 🌟│  │ ← If applicable
│   │                │  │
│   │ SCORE  │  BEST │  │ ← Stats
│   │   12   │   50  │  │
│   │                │  │
│   │ 🏆 Level 3     │  │ ← Level reached
│   │                │  │
│   │ [HOME][RESTART]│  │ ← Buttons
│   └─────────────────┘  │
│                         │
└─────────────────────────┘
```

## Color Codes

```css
/* Bird */
Primary:  #5DADE2  /* Light blue */
Wing:     #3498DB  /* Medium blue */
Eye:      White + Black
Beak:     #F39C12  /* Orange */

/* Pipes */
Body:     #2C3E50  /* Dark gray-blue */
Cap:      #34495E  /* Slightly lighter */
Edge:     #1A252F  /* Detail lines */

/* Background */
Sky Top:  #87CEEB  /* Sky blue */
Sky Bot:  #B0E2FF  /* Light sky blue */
Clouds:   White (70% opacity)

/* Ground */
Earth:    #DEB887  /* Burlywood */
Grass:    #9ACD32  /* Yellow green */
Detail:   #CD853F  /* Peru */

/* UI Elements */
Gold:     #F39C12  /* Score, title */
Green:    #27AE60  /* Start, restart */
Red:      #E74C3C  /* Game over */
Blue:     #3498DB  /* Info */
Purple:   #8E44AD  /* Level 10 */
```

## Responsive Design

The game automatically adapts to your device screen:
- Bird positioned at 20% from left edge
- Pipes spawn at right edge
- Gap size and pipe height calculated dynamically
- Ground height fixed at 100px
- Overlay elements positioned relative to screen size

## Level Color Coding

The level indicator changes color based on difficulty:
- **Levels 1-2:** Green (#27AE60) - Easy
- **Levels 3-4:** Blue (#3498DB) - Medium
- **Levels 5-6:** Orange (#E67E22) - Hard
- **Levels 7-8:** Red (#E74C3C) - Very Hard
- **Levels 9-10:** Purple (#8E44AD) - Extreme

## Animation Details

### Bird
- **Idle:** Gentle bob effect on start screen
- **Flapping:** Rotates upward (-0.3 rad)
- **Falling:** Rotates downward (0.5 rad)
- **Wing:** Small oval that follows bird

### Pipes
- **Movement:** Smooth horizontal scrolling
- **Oscillation:** Vertical sine wave (levels 5-10)
- **Spawning:** Every 2 seconds

### Ground
- **Scrolling:** Continuous texture loop
- **Speed:** 100 px/s
- **Pattern:** Grass blades and detail lines

### UI
- **Score:** Pops when incremented
- **Level Up:** Color transition
- **Game Over:** Fade in with scale animation

## Reference Image Match

The implementation closely matches your provided reference image:
- ✅ Blue bird character
- ✅ Dark blue pipes with caps
- ✅ Sky blue background
- ✅ Green/brown ground
- ✅ Clean, simple art style
- ✅ Vertical pipe arrangement
- ✅ Gap in middle for bird passage

## Assets

The game uses **custom Canvas rendering** for all graphics:
- No external image files needed
- Pure Dart/Flutter rendering
- Scalable vector-style graphics
- Consistent across all devices
- Easy to modify colors/styles

## Performance

Target specifications:
- **Frame Rate:** 60 FPS
- **Update Rate:** ~16.7ms per frame
- **Render Time:** <10ms per frame
- **Memory:** Minimal (no textures)
- **Battery:** Optimized for mobile

---

**The game visual design matches the reference screenshot while adding polish and responsive features!** 🎨✨
