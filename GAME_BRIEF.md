# GAME BRIEF: Roly Quest (prototype)

Engine: Godot 4.7, GDScript, Compatibility renderer. The developer is a beginner: keep code simple and explain it.
Genre: 2D side-scrolling platformer, flat vector style. Assets exist in assets/, but build with placeholders first and swap later.
Character: a round teal ball named Roly. Controls: A = left, D = right, Space = jump.
Objective: reach the finish flag. 3 levels: (1) basics, walk and jump; (2) spikes and gaps; (3) mixed plus one moving platform.
Hazards: spikes and falling into a pit = instant death and respawn; static monsters moving up and down = lose 1 of 3 lives; wooden blocks as bridges; uneven platform heights.
Collectibles: coins, 1-3 stars per level. No timer.
Art: one theme for all levels (warm forest silhouette background, stone ground with grass lip).

RULES FOR THE AI ASSISTANT
1. Before changing any file: explain the proposed solution, list files to change or create, and WAIT for approval.
2. After approval implement only what is required, one feature at a time.
3. Godot 4 syntax only (@export, @onready, signals).
4. Signals are connected manually in the Node > Signals panel. Do NOT add .connect() in code for those signals.
5. Do not modify project.godot, assets, or unrelated files unless asked and approved.
6. Visuals must be separate from logic: each object is its own scene with a Visual node, so assets can be swapped without code changes.
7. Tell me exactly which nodes to add in the editor, positions and sizes, which node gets the script, and how to test.
8. If something is unclear, ask a short question instead of guessing.
