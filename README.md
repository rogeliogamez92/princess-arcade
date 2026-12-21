# R36H Princess Games

A collection of gentle, no-fail, reading-free **LÖVE2D** (`640×480`) games designed for a 4-year-old who loves princesses and unicorns, built for the **R36H** handheld (ArkOS) and playable on Windows.

## Games

- **Butterfly Catcher** (`games/butterfly-catcher/`) — Walk an enchanted garden and swing a sparkly net to catch butterflies and fairies.
- **Candy Drop** (`games/candy-drop/`) — 3-lane Match-3 drop game in a pastel sweet shoppe.
- **Crown Quest** (`games/crown-quest/`) — Cozy side-scrolling princess platformer with a magic wand, treasure chests, and cute grumpy monsters.
- **Doggie Run** (`games/doggie-run/`) — Pastel backyard maze game starring a crowned puppy.
- **Hungry Hippo** (`games/hungry-hippo/`) — 1-player chomping game with bouncing colorful balls.
- **Magic Bubbles** (`games/magic-bubbles/`) — Fly a pastel fairy to pop iridescent soap bubbles.
- **Mermaid Rings** (`games/mermaid-rings/`) — Underwater water-ring-toss toy with left/right water jets.
- **Plushie Claw** (`games/plushie-claw/`) — Pastel claw machine with 10 storybook plushies.
- **Pony Hop** (`games/pony-hop/`) — 3-lane side-scrolling pony adventure with carrots and gentle hops.
- **Princess Arcade** (`games/princess-arcade/`) — All-in-one carousel launcher that automatically bundles every other game into a single `.love` archive.
- **Princess Snake** (`games/princess-snake/`) — Gentle snake game with a sparkly princess caterpillar.
- **Rainbow Bricks** (`games/rainbow-bricks/`) — No-fail princess Breakout with a rainbow-cloud paddle.
- **Royal Cruise** (`games/royal-cruise/`) — Top-down 3-lane royal convertible cruise with a musical horn.
- **Sparkle Pinball** (`games/sparkle-pinball/`) — Fairy-tale pinball with a soft cloud cushion between flippers.
- **Squeaky Boop** (`games/squeaky-boop/`) — Garden Whac-A-Mole with a star squeaky hammer.
- **Star Pop** (`games/star-pop/`) — Magic-wand wave popper on a fluffy cloud terrace.
- **Starry Basket** (`games/starry-basket/`) — Twilight meadow catching game with a fairy princess.
- **Twinkle Box** (`games/twinkle-box/`) — Musical wind-up toy with C Major Pentatonic notes.
- **Unicorn Jump** (`games/unicorn-jump/`) — Vertical rainbow-platform hopper collecting stars.

## Playing & Porting

- **Play locally (Windows):** Run `.\play.ps1` (requires [LÖVE2D](https://love2d.org/) installed at `C:\Program Files\LOVE\love.exe`) to launch any individual game or `princess-arcade`.
- **Deploy to R36H:** Insert your R36H `EASYROMS` SD card and run `.\port-to-r36h.ps1` (or press `P` inside `play.ps1`). It packages **Princess Arcade** (bundling all games and referenced shared assets), copies cover art to `love2d\images\`, and updates `gamelist.xml`.
- **Controls:** D-Pad / Left Stick + A/B on R36H (Arrow keys / WASD on PC). **Start + Select** (or **Escape**) quits. Inside `Princess Arcade`, a single press of **Start** or **Select** (or **Escape/Backspace**) returns to the selector.

## Conventions

See [AGENTS.md](AGENTS.md) for design guidelines, audio normalization specs, sprite sheet rules, and repository layout.
