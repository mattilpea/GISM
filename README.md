# Volleyball Game (GISM Prototype)

**⚠️ EARLY PROJECT — ONE OF MY FIRST COMPLETE MULTIPLAYER GAMES**

A multiplayer Roblox volleyball-style game built as an early full-game development project using a Rojo-based workflow.

> This project was also created as part of an attempt to apply for a scripter role in a development community server, focusing heavily on demonstrating game systems and architecture.

---

## Overview

This project is a Roblox volleyball-style multiplayer prototype and represents one of my first complete multiplayer game systems, built around a custom game architecture system called **GISM (Game Internal State Manager)**. built around a custom game architecture system called **GISM (Game Internal State Manager)**.

It was developed during the early stages of my full-game development journey, focusing on building complete gameplay loops rather than isolated mechanics.

The project emphasizes:

* Game state management
* Round-based multiplayer flow
* Zone-based gameplay logic
* Server-authoritative control systems
* Modular Roblox development using Rojo

---

## Core System: GISM (Game Internal State Manager)

The heart of the project is a large server-side script responsible for controlling the entire game flow.

### Key Responsibilities

* Managing game sessions (start, restart, end conditions)
* Handling player lifecycle (ready → in-game → eliminated)
* Controlling round progression
* Managing ball events via BindableEvents
* Assigning players to zones dynamically
* Handling win/loss conditions

---

## Gameplay Systems

### 🏐 Round Management

The game runs in structured rounds where players are moved between states and arenas are generated dynamically based on player count.

### 🟦 Zone Calculation System

A custom polygon-based system determines player zones in the arena:

* Supports multi-sided arenas (dynamic polygons)
* Uses trigonometry to generate vertices
* Includes a special case for diamond/ellipse-like shapes
* Determines hit zones based on 2D projection logic

### ❤️ Lives System

Players have a limited number of lives:

* Losing a round reduces lives
* At 0 lives, player is eliminated
* Remaining players continue until a winner is determined

### ⚡ Ball Detection System

Uses a BindableEvent system to detect ball interactions between scripts:

* Tracks ball position updates
* Triggers zone-based loss detection

### 🔁 Game Loop Architecture

Instead of relying on a single infinite loop, the system uses:

* Event-driven triggers
* Recursive restart logic (`restartGameLogic`)
* Controlled round timers

---

## Project Structure

```text
src/
├── ReplicatedStorage/
│   ├── Assets/
│   ├── Bindables/
│   └── Header
├── ServerScriptService/
│   ├── RoundsManager
│   └── GISM (core script)
├── Workspace/
│   ├── ReadyPlayers
│   ├── playersInGame
│   └── currentGame
```

---

## Development Stack

* Roblox Studio
* Luau
* Rojo
* Git + GitHub
* Visual Studio Code

---

## Design Notes

This system was designed with performance and simplicity in mind during early development:

* Heavy use of direct Vector3 math instead of complex CFrame chains
* Modular functions for repeated logic (e.g., cleanup, zone detection)
* Debug-driven development using live header updates
* Server-focused authority over game state

---

## Important Script Highlights

The main script (~200+ lines excluding comments) demonstrates:

* Full multiplayer lifecycle management
* Procedural arena zone generation
* Dynamic player assignment
* Event-based ball interaction system
* Recursive round handling system

---

## Notes

This project represents one of my earliest attempts at building a complete multiplayer game system rather than isolated mechanics.

Some systems may appear experimental or over-engineered as part of the learning process.

---

## Math & Geometry

This project makes heavy use of real-time geometry and vector math to drive gameplay systems.

### 1. Regular Polygon Generation

The arena zones are generated using the unit circle:

x = cx + r sin(θ)
z = cz + r cos(θ)

where:

* θ = 2π / n (n = number of sides)
* r = radius from center

This creates evenly spaced vertices forming a regular polygon.

### 2. 2D Projection

All calculations ignore height (Y-axis), reducing 3D space into a 2D XZ plane for simpler collision logic.

### 3. Point-In-Triangle Test

Zone detection is handled using an orientation test based on cross-product logic:

(x1 - x3)(z2 - z3) - (x2 - x3)(z1 - z3)

This determines whether a point lies inside a triangle subdivision of the polygon.

### 4. Vector Dot Product (Diamond Case)

For special shapes, containment is verified using dot products:

a · b = |a||b|cos(θ)

This checks directional alignment between edges and the test point.

### 5. Ellipse Transformation (Special Zones)

Some shapes use weighted sine/cosine components:

x = a cos(θ) + b sin(θ)

This allows non-uniform stretching (ellipse-like arena shaping).

---

## Early Project Note

This is one of my earliest full-game development projects. It was built while learning how to structure complete multiplayer gameplay systems, and should be viewed as a development milestone rather than a polished production release.

## Author

Created by mattilpea
Roblox / Discord / Twitter / YouTube: @mattilpea
