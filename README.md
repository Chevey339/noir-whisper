# Noir Whisper

You play a detective in a small pixel-art setting such as an inn. Walk around, collect clues, and interrogate 3–5 LLM-driven NPCs with free-text questions. Each NPC has a personality, secrets, and lies. Accuse the culprit to win.

## Run it

1. Open this folder in [Godot 4.x](https://godotengine.org/download/) (4.2 or later).
2. Press F5 (or Run Project).
3. Controls:
   - Move: WASD or arrow keys
   - Talk: walk up to Innkeeper Mabel and press E
   - Type a question in the box and press Enter
   - Esc closes the dialogue

NPC replies are an offline mock for now. A real LLM call is stubbed in `scripts/llm_client.gd`. If you set an API key later, read it from the `NOIR_WHISPER_LLM_API_KEY` environment variable or the `noir_whisper/llm_api_key` project setting — never hard-code a key.

## Planned features

- Godot 4 2D tilemap scene
- Free-text dialogue via HTTP calls to an LLM API
- Clue notebook
- Suspect relationship board
- Case generator with different culprits

## Tech

- Godot 4
- GDScript
- LLM API over HTTP

## Roadmap

- Week 1: playable single-room prototype with one NPC
- Week 2: three NPCs, clue notebook, accusation ending
- Later: more cases, Web export

## Status

Playable prototype: one room, one NPC (mock replies)

## License

MIT
