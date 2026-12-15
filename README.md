# godot-starter

A small Godot 4 precision platformer. Move with WASD or the arrow keys, jump with C or Space, dash with X or Shift. On a touch screen, the stick and buttons feed those same actions.

Godot is pinned to **4.7.2** and tests use **GUT 9.7.1**. That GUT release supports Godot 4.7.x. Godot 4.8 is newer than any GUT release, so the engine stays on 4.7.2. CI reads the pin from `GODOT_VERSION`.

## Play

https://ankush-sharma-code.github.io/godot-starter/

Pull requests publish a preview at `https://ankush-sharma-code.github.io/godot-starter/pr/<number>/`.

## Tests

From the project root, with Godot 4.7.2 on your `PATH`:

```
godot --headless --import
godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://test -ginclude_subdirs -gexit
```

The runner exits non-zero if a test fails.
