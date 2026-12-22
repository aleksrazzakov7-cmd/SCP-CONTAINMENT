# SCP: CONTAINMENT

A mobile-first, realistic 3D multiplayer horror game prototype built with Unity and C#.

## Current project direction
- Platforms: Android first; PC development/testing support.
- Camera: first-person and third-person.
- Multiplayer: planned authoritative server architecture.
- Visual direction: realistic, dark research-facility atmosphere.
- Core loop: explore, complete objectives, survive containment breaches, and extract.

## Development status
This repository contains the initial Unity project foundation and gameplay systems. It is not yet a finished game or an installable APK.

## Unity setup
1. Install Unity Hub on a computer and use a supported Unity LTS editor with Android Build Support.
2. Open this repository as a Unity project.
3. Let Unity import the Assets and resolve packages.
4. Create a scene named `Facility` and add a Player object with a CharacterController and the `PlayerController` script.
5. Add a child Camera and assign it to the controller.
6. Add doors with a collider and the `InteractableDoor` script.

## Planned milestones
1. Playable facility blockout and movement.
2. Interaction, doors, objectives, inventory and items.
3. SCP entities and AI behaviours.
4. Multiplayer networking and server authority.
5. Mobile UI, optimization, testing and Android builds.

SCP names and concepts belong to their respective rights holders. This is an independent fan project and is not affiliated with the SCP Wiki or its contributors.
