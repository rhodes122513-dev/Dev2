# Galactic Colonies - Godot 4 Port

A space colony management game with CP437 ASCII graphics, ported from the original ncurses C implementation.

## Features

- **4 Playable Factions:**
  - United Earth (balanced)
  - Terran Directorate (industrial focus)
  - Void Pioneers (exploration focus)
  - Abyssal Collective (aquatic species - can only colonize ocean worlds)

- **Galaxy Exploration:**
  - 60 procedurally generated star systems
  - Multiple planet types: Rocky, Desert, Ocean, Ice, Terran, Lush, Gas Giant, Dead, Volcanic, Toxic
  - Moons with mineral bonuses
  - Hyperlane travel network

- **Colony Management:**
  - 8 building types: Mine, Farm, Factory, Lab, Shipyard, Fortress, City, Housing
  - Population growth and food management
  - Resource extraction (Iron, Alloy, Crystal, Fuel)
  - Research system

- **Military:**
  - Ship construction and fleet movement
  - Army training and planetary defense
  - Fortress buildings provide defense bonuses

## Controls

### Global
- `Q` - Quit game
- `P` or `SPACE` - Pause/unpause
- `+` / `-` - Adjust game speed
- `TAB` - Go back one view level

### Galaxy View
- Arrow keys or WASD - Navigate between stars
- `ENTER` - Enter selected star system
- `S` - Send ship (when ships available)

### System View
- Left/Right or A/D - Select planet
- `ENTER` - View planet surface
- `C` - Colonize planet (if eligible) or manage colony

### Colony View
- `B` - Open build menu
- `D` - Open demolish menu
- `S` - Build ship (requires Shipyard)
- `A` - Train army (requires Fortress)
- Arrow keys - Navigate menus
- `ENTER` - Confirm selection
- `ESC` - Cancel menu

## Project Structure

```
galactic_colonies/
├── project.godot           # Godot project file
├── icon.svg                # Project icon
├── assets/
│   └── fonts/
│       └── cp437_16x16.png # CP437 bitmap font (16x16 characters)
├── scenes/
│   └── main.tscn           # Main game scene
└── scripts/
    ├── main.gd             # Main controller
    ├── game_data.gd        # Global autoload with game state
    ├── cp437_terminal.gd   # CP437 terminal renderer
    ├── game_renderer.gd    # Draws all game views
    ├── input_handler.gd    # Processes player input
    ├── galaxy_generator.gd # Procedural galaxy generation
    └── game_logic.gd       # Game mechanics
```

## CP437 Character Set

The game uses the Code Page 437 character set for authentic ASCII graphics:
- Box drawing characters (single and double line)
- Shading blocks (░▒▓█)
- Special symbols (☼ ♦ ♣ ♠ ♥ Θ Ω ≈ ° ·)
- Full alphanumeric set

## Technical Notes

- Resolution: 100x38 characters (1600x608 pixels at 16x16)
- 16-color CGA-style palette
- Real-time with pause (Paradox-style)
- Perlin noise terrain generation

## Requirements

- Godot 4.2+
- The CP437 font bitmap (included)

## Building

1. Open the project in Godot 4.2+
2. The CP437 font should auto-import
3. Run with F5 or export for your platform

## Credits

Based on the original ncurses C implementation.
CP437 bitmap font from standard DOS/terminal character sets.

## License

This project is provided as-is for educational purposes.
